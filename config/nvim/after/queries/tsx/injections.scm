; extends

; styled.*`...`
((call_expression
  function: (member_expression
    object: (identifier) @_styled
    (#eq? @_styled "styled"))
  arguments: (template_string) @injection.content)
  (#offset! @injection.content 0 1 0 -1)
  (#set! injection.language "css"))

; createGlobalStyle`...`
((call_expression
  function: (identifier) @_global
  arguments: (template_string
    (string_fragment) @injection.content))
  (#eq? @_global "createGlobalStyle")
  (#set! injection.language "css"))
