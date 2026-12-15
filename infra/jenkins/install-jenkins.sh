#!/bin/bash
set -euo pipefail

dnf install -y fontconfig java-21-amazon-corretto git python3 python3-pip
curl -fsSL --retry 3 https://pkg.jenkins.io/rpm-stable/jenkins.repo -o /etc/yum.repos.d/jenkins.repo
rpm --import https://pkg.jenkins.io/rpm-stable/jenkins.io-2026.key
curl -fsSL --retry 3 https://rpm.releases.hashicorp.com/AmazonLinux/hashicorp.repo -o /etc/yum.repos.d/hashicorp.repo
dnf install -y jenkins terraform
systemctl enable --now jenkins