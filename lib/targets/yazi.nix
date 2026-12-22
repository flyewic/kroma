{
  mkYaziTheme =
    palette:
    let
      s = palette.semanticWithHash;
      sel = {
        fg = s.selectionFg;
        bg = s.selectionBg;
      };
      marker = c: {
        fg = c;
        bg = c;
      };
      mkRules = fg: mimes: map (mime: { inherit mime fg; }) mimes;
      mkDirIcon = name: text: fg: { inherit name text fg; };
      mkCondIcon = cond: text: fg: {
        "if" = cond;
        inherit text fg;
      };
    in
    {
      mgr = {
        cwd.fg = s.secondary;
        find_keyword = {
          fg = s.warning;
          bold = true;
        };
        find_position.fg = s.tertiary;
        marker_copied = marker s.success;
        marker_cut = marker s.error;
        marker_marked = marker s.secondary;
        marker_selected = marker s.accent;
        border_style.fg = s.border;
        count_copied = {
          fg = s.onSuccess;
          bg = s.success;
        };
        count_cut = {
          fg = s.onError;
          bg = s.error;
        };
        count_selected = {
          fg = s.onAccent;
          bg = s.accent;
        };
      };
      tabs = {
        active = {
          fg = s.onAccent;
          bg = s.accent;
        };
        inactive = {
          fg = s.fgMuted;
          bg = s.surfaceContainer;
        };
      };
      indicator = {
        current = sel;
        parent = {
          fg = s.fgBright;
          bg = s.surfaceContainer;
        };
        preview.underline = true;
      };
      mode = {
        normal_main = {
          fg = s.onAccent;
          bg = s.accent;
          bold = true;
        };
        normal_alt = {
          fg = s.accent;
          bg = s.surfaceContainer;
        };
        select_main = {
          fg = s.onSecondary;
          bg = s.secondary;
          bold = true;
        };
        select_alt = {
          fg = s.secondary;
          bg = s.surfaceContainer;
        };
        unset_main = {
          fg = s.onError;
          bg = s.error;
          bold = true;
        };
        unset_alt = {
          fg = s.error;
          bg = s.surfaceContainer;
        };
      };
      status = {
        overall.bg = s.surfaceContainerLow;
        progress_label = {
          fg = s.fgBrightest;
          bold = true;
        };
        progress_normal = {
          fg = s.accent;
          bg = s.surfaceContainer;
        };
        progress_error = {
          fg = s.error;
          bg = s.surfaceContainer;
        };
        perm_type.fg = s.accent;
        perm_read.fg = s.warning;
        perm_write.fg = s.error;
        perm_exec.fg = s.success;
        perm_sep.fg = s.fgSubtle;
      };
      pick = {
        border.fg = s.accent;
        active.fg = s.tertiary;
        inactive.fg = s.fg;
      };
      input = {
        border.fg = s.accent;
        title.fg = s.fgBright;
        value.fg = s.fg;
        selected.reversed = true;
      };
      cmp = {
        border.fg = s.accent;
        active = sel;
        inactive.fg = s.fg;
      };
      tasks = {
        border.fg = s.accent;
        title.fg = s.fgBright;
        hovered = sel;
      };
      which = {
        mask.bg = s.surfaceContainerLow;
        cand.fg = s.secondary;
        rest.fg = s.fgMuted;
        desc.fg = s.fg;
        separator_style.fg = s.fgSubtle;
      };
      confirm = {
        border.fg = s.accent;
        title.fg = s.fgBright;
        content.fg = s.fg;
        list.fg = s.fg;
        btn_yes = {
          fg = s.onAccent;
          bg = s.accent;
          bold = true;
        };
        btn_no.fg = s.fg;
      };
      spot = {
        border.fg = s.accent;
        title.fg = s.fgBright;
        tbl_col.fg = s.secondary;
        tbl_cell = sel;
      };
      help = {
        on.fg = s.secondary;
        run.fg = s.tertiary;
        desc.fg = s.fg;
        hovered = sel;
        footer.fg = s.fgMuted;
      };
      notify = {
        title_info.fg = s.info;
        title_warn.fg = s.warning;
        title_error.fg = s.error;
      };
      filetype.rules =
        mkRules s.secondary [ "image/*" ]
        ++ mkRules s.warning [
          "video/*"
          "audio/*"
        ]
        ++ mkRules s.tertiary [
          "application/zip"
          "application/gzip"
          "application/tar"
          "application/bzip"
          "application/bzip2"
          "application/7z-compressed"
          "application/rar"
          "application/xz"
        ]
        ++ mkRules s.success [
          "application/doc"
          "application/pdf"
          "application/rtf"
          "application/vnd.*"
        ]
        ++ [
          {
            url = "*/";
            fg = s.accent;
            bold = true;
          }
          {
            mime = "*";
            inherit (s) fg;
          }
        ];
      # Override Yazi 26+ built-in truecolor hex icons so light/dark themes stay cohesive.
      icon = {
        dirs = [
          (mkDirIcon ".config" "" s.orange)
          (mkDirIcon ".git" "" s.secondary)
          (mkDirIcon ".github" "" s.accent)
          (mkDirIcon ".npm" "" s.accent)
        ]
        ++ map (p: mkDirIcon (builtins.elemAt p 0) (builtins.elemAt p 1) s.secondary) [
          [
            "Desktop"
            ""
          ]
          [
            "Development"
            ""
          ]
          [
            "Documents"
            ""
          ]
          [
            "Downloads"
            ""
          ]
          [
            "Library"
            ""
          ]
          [
            "Movies"
            ""
          ]
          [
            "Music"
            ""
          ]
          [
            "Pictures"
            ""
          ]
          [
            "Public"
            ""
          ]
          [
            "Videos"
            ""
          ]
        ];
        conds = [
          (mkCondIcon "orphan" "" s.fg)
          (mkCondIcon "link" "" s.fgMuted)
        ]
        ++ map (p: mkCondIcon (builtins.elemAt p 0) (builtins.elemAt p 1) s.warning) [
          [
            "block"
            ""
          ]
          [
            "char"
            ""
          ]
          [
            "fifo"
            ""
          ]
          [
            "sock"
            ""
          ]
          [
            "sticky"
            ""
          ]
        ]
        ++ [
          (mkCondIcon "dummy" "" s.error)
          (mkCondIcon "dir" "" s.accent)
          (mkCondIcon "exec" "" s.success)
          (mkCondIcon "!dir" "" s.fg)
        ];
      };
    };
}
