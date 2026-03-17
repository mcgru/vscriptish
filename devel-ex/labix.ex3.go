        p := pipe.Script(
            pipe.Line(
                pipe.ReadFile("article.ps"),
                pipe.Exec("lpr"),
            ),
            pipe.RenameFile("article.ps", "article.ps.done"),
        )

