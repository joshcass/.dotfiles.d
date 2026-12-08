#!/bin/bash
# Relevant info comes from here
# https://blog.josefsson.org/2017/06/19/openpgp-smartcard-under-gnome-on-debian-9-0-stretch/

update_gpg_agent() {
  local enable_ssh
  enable_ssh="enable-ssh-support"

  if ! grep "$enable_ssh" $HOME/.gnupg/gpg-agent.conf >/dev/null 2>&1; then
    echo "Adding '$enable_ssh' to gpg-agent.conf"
    sh -c "printf $enable_ssh >> $HOME/.gnupg/gpg-agent.conf"
  else
    echo "'$enable_ssh' already added to gpg-agent.conf"
  fi
}

echo "Adding GPG key"
gpg --keyserver hkps://keys.openpgp.org --recv-keys D913515EC2DC65C490553AA07AE842952D26CD4A

echo "Linking GPG keys from Yubikey smartcard"
gpg --card-status

update_gpg_agent
