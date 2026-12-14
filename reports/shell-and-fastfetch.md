# shell and fastfetch setup

## fastfetch

the fastfetch binary is installed through the yse-yap package layout.

wrapper:

/data/opt/bin/fastfetch

the wrapper executes:

/data/opt/yap/fastfetch/fastfetch/fastfetch

logo:

/bkupgrade/data/opt/etc/fastfetch/logo.txt

configuration:

/etc/fastfetch/config.jsonc

the configuration uses the file logo and displays system information including os, host, kernel, uptime, packages, shell, terminal, cpu, gpu, memory, swap, disk, local ip, and color blocks.

## shell profile

the persistent interactive shell setup uses:

- /data/opt/etc/shrc
- /etc/profile.d/alice-shell.sh

the profile sets a green AliceUwU prompt with the current working directory in blue. it exports ENV so interactive sh sessions can load the custom rc file.

fastfetch is launched once per interactive shell environment using the FASTFETCH_SHOWN guard.

## validation

both shell files passed a sh -n syntax check during the session. the user confirmed that fastfetch and the prompt worked.

## notes

the setup targets the device's available sh environment. it does not assume bash or zsh is installed.
