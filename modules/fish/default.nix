{
    config,
    lib,
    pkgs,
    ...
}: {
    options.nixos-core.fish = {
        enable = lib.mkEnableOption "fish" // {default = true;};
        loginShell = {
            enable = lib.mkEnableOption "loginShell" // {default = true;};
            skipParents = lib.mkOption {
                type = lib.types.listOf lib.types.str;
                default = ["bwrap" "code" "codium"];
            };
        };
    };

    config = lib.mkIf config.nixos-core.fish.enable (lib.mkMerge [
        {
            programs.fish = {
                enable = true;

                shellAliases = {
                    ls = "eza -l";
                    la = "eza -la";
                    laa = "eza -laa";
                };

                shellInit = import ./tide.nix;

                interactiveShellInit = ''
                    set fish_greeting

                    functions --erase l ll

                    function cat --wraps bat
                        if test (count $argv) -gt 0
                            and path is -f -- $argv
                            and not string match -qv 'image/*' (file --brief --mime-type -- $argv)
                            chafa -- $argv
                        else
                            bat $argv
                        end
                    end

                    set _make_sparse_prompt false
                    function _sparse_prompt --on-event=fish_prompt
                        if test "$_make_sparse_prompt" = true
                            echo
                        else
                            set _make_sparse_prompt true
                        end
                    end

                    function clear --wraps=clear
                        set _make_sparse_prompt false
                        command clear $argv
                    end
                '';
            };

            documentation.man.cache.enable = false;

            environment.systemPackages = with pkgs.fishPlugins; [bass tide zoxide-fish];
            environment.variables.SHELL = "${config.programs.fish.package}/bin/fish";
        }
        (lib.mkIf config.nixos-core.fish.loginShell.enable {
            programs.bash.interactiveShellInit = let
                skipParents = lib.strings.concatMapStringsSep " && " (
                    cmd: "$_parent != \"${cmd}\""
                ) (["fish"] ++ config.nixos-core.fish.loginShell.skipParents);
            in ''
                _parent=$(${pkgs.procps}/bin/ps --no-header --pid=$PPID --format=comm)
                if [[ ${skipParents} && -z "$BASH_EXECUTION_STRING" ]]
                then
                    unset _parent
                    shopt -q login_shell && LOGIN_OPTION='--login' || LOGIN_OPTION=""
                    exec ${config.programs.fish.package}/bin/fish $LOGIN_OPTION
                fi
                unset _parent
            '';
        })
    ]);
}
