# PostgreSQL and PL/pgSQL highlighting. Replaces the `sql` extension, whose
# grammar does not know PL/pgSQL, and takes over its language name: the language
# server and the Freemarker injection look for `SQL`.
{
  callPackage,
  fetchFromGitHub,
  runCommand,
  tree-sitter,
}:
let
  # The revision pinned by the extension, which its queries match.
  grammar = fetchFromGitHub {
    owner = "gmr";
    repo = "tree-sitter-postgres";
    rev = "d45d6c993ee0dde1a0f2f61f142a56b6bb048f53";
    fetchLFS = true;
    hash = "sha256-JT2bZ87oZF3yVfr4WlVA8Y9vRNlvQVfDbXvY6E67vvU=";
  };
  # Zed injects function bodies with their dollar quotes, which upstream rejects.
  plpgsql = runCommand "tree-sitter-plpgsql" { nativeBuildInputs = [ tree-sitter ]; } ''
    cp -r --no-preserve=mode ${grammar}/plpgsql $out
    cd $out
    patch -p1 < ${./dollar-quote.patch}
    XDG_CACHE_HOME=$TMPDIR tree-sitter generate --js-runtime native
  '';
in
callPackage ../zed-extension.nix { } rec {
  id = "postgres";
  version = "1.0.0";
  src = fetchFromGitHub {
    owner = "gmr";
    repo = "zed-postgres";
    rev = "71609f35df47d29815091f6287eca997369595b2";
    hash = "sha256-xHgDIxc3K1649e2HtiWY4KdWP7/kv/nohxwr78U18CQ=";
  };
  # Injections resolve by language name or path suffix, hence the extra suffixes.
  postPatch = ''
    rm -r languages/pglifecycle examples
    sed -i '/^# YAML grammar/,$d' extension.toml
    substituteInPlace languages/postgres/config.toml \
      --replace-fail 'name = "PostgreSQL"' 'name = "SQL"' \
      --replace-fail '["sql", "psql", "pgsql"]' '["sql", "psql", "pgsql", "postgres"]'
    substituteInPlace languages/plpgsql/config.toml \
      --replace-fail 'grammar = "plpgsql"' $'grammar = "plpgsql"\npath_suffixes = ["plpgsql"]'
    cp ${./injections.scm} languages/postgres/injections.scm
    echo '(decl_datatype (type_name (dotted_name (any_identifier (identifier) @type))))' >> languages/plpgsql/highlights.scm
  '';
  grammars = {
    postgres = "${grammar}/postgres";
    inherit plpgsql;
  };
}
