"$schema" = 'https://starship.rs/config-schema.json'
# {{LABEL}} prompt (rendered from themes/reliquary/tpl/starship.toml.tpl).
# The previous kaomoji prompt is in themes/kaomoji/.

add_newline = true
format = """
[{{PROMPT_LEAD}}](#{{ACCENT}})[$username](bold #{{FG}})[@](#{{LINE}})$hostname[ :: ](#{{LINE}})$directory$git_branch$git_status$git_state$python$nodejs$rust$cmd_duration$jobs
$character"""

[username]
show_always = true
style_user = "bold #{{FG}}"
style_root = "bold #{{ALERT}}"
format = "[$user]($style)"

[hostname]
ssh_only = false
trim_at = "."
format = "[$hostname]($style)"
style = "#{{MUTED}}"
ssh_symbol = "↯"

[directory]
style = "#{{FG}}"
read_only = " ⊘"
read_only_style = "#{{ALERT}}"
truncation_length = 4
truncation_symbol = "…/"
format = "[$path]($style)[$read_only]($read_only_style) "

[git_branch]
symbol = ""
format = "[// ](#{{LINE}})[$symbol$branch]($style) "
style = "#{{DATA}}"

[git_status]
style = "#{{ALERT}}"
format = '([\[$all_status$ahead_behind\]]($style) )'

[git_state]
style = "bold #{{ALERT}}"
format = "[$state( $progress_current/$progress_total)]($style) "

[python]
symbol = "py "
style = "#{{MUTED}}"
format = "[$symbol$version( $virtualenv)]($style) "

[nodejs]
symbol = "js "
style = "#{{MUTED}}"
format = "[$symbol$version]($style) "

[rust]
symbol = "rs "
style = "#{{MUTED}}"
format = "[$symbol$version]($style) "

[cmd_duration]
min_time = 2000
style = "#{{WARN}}"
format = "[t+$duration]($style) "

[jobs]
symbol = "&"
style = "#{{ALERT}}"

[character]
success_symbol = "[{{PROMPT_OK}}](#{{DATA}})"
error_symbol = "[{{PROMPT_ERR}}](bold #{{ALERT}})"
vimcmd_symbol = "[{{PROMPT_VI}}](#{{FG}})"
