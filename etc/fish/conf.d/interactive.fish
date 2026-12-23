if status is-interactive
    # Branding di benvenuto bolina ⛵
    function fish_greeting
        if type -q fastfetch
            fastfetch
        end
    end

    # Pulisce le immagini Kitty residue (es. logo fastfetch) prima di eseguire comandi
    function __bolina_clear_kitty_graphics --on-event fish_preexec
        if test "$TERM" = "xterm-kitty"
            printf '\e_Ga=d\e\\'
        end
    end

    # Inizializzazione Starship
    if type -q starship
        starship init fish | source
    end

    # Inizializzazione Zoxide
    if type -q zoxide
        zoxide init fish | source
    end

    # Inizializzazione FZF
    if type -q fzf
        fzf --fish | source
    end

    # Aliases
    alias ls='ls --color=auto'
    alias ll='ls -lh'
    alias la='ls -lAh'
    alias ..='cd ..'
    alias ...='cd ../..'

    # Integrazione VTE (per tracking directory nel terminale)
    if test -f /etc/profile.d/vte.sh; and type -q bass
        bass source /etc/profile.d/vte.sh
    end
end
