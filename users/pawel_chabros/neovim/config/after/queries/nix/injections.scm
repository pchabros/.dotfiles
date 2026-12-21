;; extends

; Inject `/* python */ ''...''` as one region, `${...}` included, so otter's
; LSP doesn't see the code cut apart at every interpolation.
((comment) @_lang
  .
  (indented_string_expression) @injection.content
  (#lua-match? @_lang "^/%*%s*python%s*%*/$")
  (#offset! @injection.content 0 2 0 -2)
  (#set! injection.include-children)
  (#set! injection.language "python"))
