{
    lib,
    pkgs,
    ...
}: {
    # move to import from flake-inputs.nixpkgs-unstable once
    # https://github.com/NixOS/nixpkgs/pull/537239 gets merged
    #
    # remove when updating from 26.11
    imports = let
        jujutsuModule = builtins.fetchurl {
            url = "https://raw.githubusercontent.com/GraysonTinker/nixpkgs/90da9fceb6d28e094b3184ec75150aafe6ea4201/nixos/modules/programs/jujutsu.nix";
            sha256 = "0qj5zdg5bcnm6qv0v70dn8rmk37wvsb7phi4nab3wk0ckagb0y9g";
        };
    in [
        (builtins.toFile "jujutsu.nix" (builtins.replaceStrings
            [''assertion = versionAtLeast "0.43.0" cfg.package.version;'']
            [''assertion = versionAtLeast cfg.package.version "0.43.0";'']
            (builtins.readFile jujutsuModule)))
    ];

    programs.jujutsu = let
        commit-time-to-author = pkgs.callPackage ./commit-time-to-author {};
    in {
        enable = true;
        settings = {
            aliases = {
                all = ["log" "-r" "all()"];
                wip = ["log" "-r" "wip()"];
                commit-time-to-author = ["util" "exec" "--" (lib.getExe commit-time-to-author)];
                word-diff = ["util" "exec" "--" (lib.getExe pkgs.git) "diff" "--word-diff=color"];
            };

            revsets.log = "@ | ancestors(immutable_heads().., 17) | trunk()";

            revset-aliases = {
                "wip()" = "::visible_heads() ~ ::bookmarks() ~ ::remote_bookmarks() ~ empty()";
                "immutable_heads()" = "builtin_immutable_heads()"; # https://github.com/NixOS/nixpkgs/pull/537239/changes#r4826359372
            };

            templates.draft_commit_description = let
                draft_commit_description = ''

                    JJ: -------------------------------------------- ʌ ------------------- ʌ
                    JJ: max commit message length:   soft limit (50) ┘     hard limit (72) ┘

                    JJ: This commit contains the following changes:
                '';
            in ''
                concat(
                    description,
                    surround(
                        "${draft_commit_description}", "",
                        indent("JJ:     ", diff.stat(72)),
                    ),
                )
            '';

            ui = {
                default-command = "log";
                diff-editor = ":builtin";
            };

            user = {
                name = "Bobbe";
                email = "maxschlecht@web.de";
            };
        };
    };
}
