; Bodies of functions, procedures and DO blocks. Upstream matches on LANGUAGE,
; but misses the quoted form.
((func_as
  (Sconst
    (dollar_quoted_string) @injection.content))
 (#match? @injection.content "(?i)\\bbegin\\b")
 (#set! injection.language "plpgsql"))

((dostmt_opt_item
  (Sconst
    (dollar_quoted_string) @injection.content))
 (#set! injection.language "plpgsql"))
