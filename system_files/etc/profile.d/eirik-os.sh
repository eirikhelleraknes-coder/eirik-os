# eirik-os environment for login shells
# Global npm packages (Claude Code, Gemini CLI, ...) go to your home folder - no sudo needed.
export NPM_CONFIG_PREFIX="${HOME}/.npm-global"
case ":${PATH}:" in
    *":${HOME}/.npm-global/bin:"*) ;;
    *) export PATH="${HOME}/.local/bin:${HOME}/.npm-global/bin:${PATH}" ;;
esac

# Use Bitwarden (Flatpak) as the SSH agent when its socket exists.
_bw_sock="${HOME}/.var/app/com.bitwarden.desktop/data/.bitwarden-ssh-agent.sock"
if [ -S "${_bw_sock}" ]; then
    export SSH_AUTH_SOCK="${_bw_sock}"
fi
unset _bw_sock
