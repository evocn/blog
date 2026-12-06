// posts/*.md -> *.html
// supported:
//   # = <h1>, ## = <h2>
//   blank lines = </p><p>
//   --- = <hr>
//   html blocks like this: <a href="...">, <img src="img/...">, <b>, <i>

#import "Basic";
#import "String";
#import "File";
#import "File_Utilities";
#import "Compiler";

PAGE :: #string END
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<link rel="stylesheet" href="style.css">
<link rel="icon" type="image/x-icon" href="/favicon.ico">
<title>alex's blog</title>
</head>
<body>
<p><a href="./">alex's blog</a></p>

%
</body>
</html>
END

#run {
    markdown_to_html :: (text: string) -> string {
        sb: String_Builder;
        lines := split(replace(text, "\r", ""), "\n");

        i := 0;
        while i < lines.count {
            t := trim(lines[i]);
            i += 1;

            if !t continue;

            if t[0] == #char "#" {
                level := 0;
                while level < t.count && t[level] == #char "#"  level += 1;
                print_to_builder(*sb, "<h%>", level);
                append(*sb, trim(advance(t, level)));
                print_to_builder(*sb, "</h%>\n", level);
            }
            else if t[0] == #char "-" {
                print_to_builder(*sb, "<hr>\n");
            }
            else {
                // A paragraph, or a raw HTML block if it starts with '<'. Runs until a blank line.
                raw := t[0] == #char "<";
                if !raw  append(*sb, "<p>");
                append(*sb, t);
                while i < lines.count && trim(lines[i]) {
                    append(*sb, "\n");
                    append(*sb, trim(lines[i]));
                    i += 1;
                }
                append(*sb, ifx raw then "\n" else "</p>\n");
            }
        }

        return builder_to_string(*sb);
    }

    escape_stray :: (text: string) -> string {
        // "amp;", "#39;" etc.
        is_entity :: (s: string) -> bool {
            n := 0;
            while n < s.count && (is_alnum(s[n]) || s[n] == #char "#")  n += 1;
            return n > 0 && n < s.count && s[n] == #char ";";
        }

        sb: String_Builder;
        for i: 0..text.count-1 {
            c    := text[i];
            next := ifx i + 1 < text.count then text[i + 1] else 0;

            if c == #char "<" && !is_alpha(next) && next != #char "/" && next != #char "!" {
                append(*sb, "&lt;");
            } else if c == #char "&" && !is_entity(advance(text, i + 1)) {
                append(*sb, "&amp;");
            } else {
                append(*sb, c);
            }
        }
        return builder_to_string(*sb);
    }

    set_build_options_dc(.{do_output = false});

    count := 0;
    for path: file_list("posts") {
        if !ends_with(path, ".md") continue;

        name := path_strip_extension(path_filename(path));
        html := markdown_to_html(escape_stray(read_entire_file(path)));
        write_entire_file(tprint("%.html", name), tprint(PAGE, html));
        count += 1;
    }

    print("Built % post(s).\n", count);
}
