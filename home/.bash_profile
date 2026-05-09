#
# ~/.bash_profile
#

[[ -f ~/.bashrc ]] && . ~/.bashrc

# Flutter (only if installed for this user)
[ -d "$HOME/flutter/bin" ] && export PATH="$HOME/flutter/bin:$PATH"
