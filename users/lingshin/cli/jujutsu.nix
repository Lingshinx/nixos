{config, ...}: {
  programs.difftastic.jujutsu.enable = false;
  programs.delta.enableJujutsuIntegration = false;

  programs.jujutsu.enable = true;
  programs.jujutsu.settings = {
    inherit (config.programs.git.settings) user;
    ui = {
      default-command = ["log" "--limit" "15"];
      merge-editor = ":builtin";
      diff-formatter = "difftastic";
    };

    aliases.index-split = {
      definition = ["split" ''--config=ui.diff-editor=["fish", "-c", "git diff | patch -R -p1 -d $output"]''];
      doc = "Git index as splitter";
    };

    templates = {
      draft_commit_description = ''
        concat(
          coalesce(description, default_commit_description, "\n"),
          "\n",
          "JJ: Change ID: " ++ format_short_change_id(change_id),
          "\n",
          surround(
            "JJ: This commit contains the following changes:\n", "",
            indent("JJ:     ", diff.summary()),
          ),
          "\n",
          "JJ: ignore-rest",
          "\n",
          stringify(diff.git()).split("\ndiff --git", 4).take(3).map(|file| file.lines().take(15).join("\n")).join("\n\ndiff --git"),
        )
      '';
    };
  };
}
