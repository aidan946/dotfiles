{ ... }:

{
  programs.bash = {
    enable = true;

    shellAliases = {
      cd = "z";
      ls = "eza";
    };

    initExtra = ''
      export PATH="$HOME/.config/emacs/bin:$PATH"

      eval "$(mise activate bash --shims)"
      eval "$(mise activate bash)"
      eval "$(mise hook-env -s bash)"

      eval "$(zoxide init bash)"
      eval "$(opam env --shell bash)"

      shopt -s promptvars

      __dotfiles_prompt() {
        local last_status=$? colour=35

        PS1='\n'
        if [[ -n $SSH_CONNECTION || -n $SSH_TTY ]] || (( EUID == 0 )); then
          PS1+='\u@\h '
        fi
        PS1+='\[\e[34m\]\w\[\e[0m\]'

        if __dotfiles_prompt_branch=$(command git symbolic-ref --quiet --short HEAD 2>/dev/null); then
          PS1+=' \[\e[90m\]''${__dotfiles_prompt_branch}\[\e[0m\]'
        fi

        (( last_status )) && colour=31
        PS1+="\n\[\e[''${colour}m\]❯\[\e[0m\] "
        return "$last_status"
      }

      # Scalar assignment updates only the first entry when PROMPT_COMMAND is an array.
      PROMPT_COMMAND="__dotfiles_prompt''${PROMPT_COMMAND:+;$PROMPT_COMMAND}"
    '';
  };
}
