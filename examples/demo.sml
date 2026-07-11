(* demo.sml - parse and render Mustache/Handlebars-style templates: plain and
   raw variable interpolation, list sections, inverted sections, comments,
   and dotted-key lookup. Deterministic: identical output on every run and
   both compilers. *)

structure T = Template

val () = print "=== sml-template demo ===\n\n"

val () = print "-- variable interpolation (escaped vs raw) --\n"
val t1 = T.parse "{{greeting}}, {{name}}! Raw: {{{raw}}}\n"
val v1 = T.Map [("greeting", T.Str "Hello"),
                 ("name", T.Str "Alice & Bob"),
                 ("raw", T.Str "<b>bold</b>")]
val () = print (T.render t1 v1)

val () = print "\n-- section: iterate over a list of maps --\n"
val t2 = T.parse "{{#items}}  - {{name}} x{{qty}}\n{{/items}}"
val v2 = T.Map [("items", T.List [
                   T.Map [("name", T.Str "apples"), ("qty", T.Num 3)],
                   T.Map [("name", T.Str "bread"), ("qty", T.Num 1)]])]
val () = print (T.render t2 v2)

val () = print "\n-- inverted section: render only when falsy/absent --\n"
val t3 = T.parse ("{{^loggedIn}}Please log in.\n{{/loggedIn}}"
                   ^ "{{#loggedIn}}Welcome back, {{name}}!\n{{/loggedIn}}")
val v3a = T.Map [("loggedIn", T.Bool false)]
val v3b = T.Map [("loggedIn", T.Bool true), ("name", T.Str "Carol")]
val () = print (T.render t3 v3a)
val () = print (T.render t3 v3b)

val () = print "\n-- comments removed, dotted-key lookup --\n"
val t4 = T.parse "{{! this is a comment }}User: {{user.name}} ({{user.role}})\n"
val v4 = T.Map [("user", T.Map [("name", T.Str "Dave"), ("role", T.Str "admin")])]
val () = print (T.render t4 v4)

val () = print "\n-- renderString convenience --\n"
val () = print (T.renderString "{{a}} + {{b}} = {{sum}}\n"
                  (T.Map [("a", T.Num 2), ("b", T.Num 3), ("sum", T.Num 5)]))
