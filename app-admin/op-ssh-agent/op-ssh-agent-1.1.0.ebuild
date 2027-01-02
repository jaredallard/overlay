# Copyright 2027 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8
inherit go-module systemd

VERSION_GIT_HASH="515292150423b5d66f1262f74e3df374e40e092b966d77b831757102a89a935c"

DESCRIPTION="SSH agent backed by 1Password, supporting any key format"
HOMEPAGE="https://git.rgst.io/jaredallard/op-ssh-agent"
SRC_URI="https://git.rgst.io/jaredallard/op-ssh-agent/archive/v${PV}.tar.gz -> ${P}.tar.gz"
SRC_URI+=" https://gentoo.rgst.io/updater_artifacts/${CATEGORY}/${PN}/${PV}/deps.tar.xz -> ${P}-deps.tar.xz"

LICENSE="GPL-3"
SLOT="0"
KEYWORDS="amd64 arm64"

BDEPEND=">=dev-lang/go-1.27"
# Loads libop_sdk_ipc_client.so from the desktop app at runtime.
RDEPEND="app-admin/1password"

RESTRICT="test"

S="${WORKDIR}/${PN}"

src_compile() {
  local v="git.rgst.io/jaredallard/op-ssh-agent/internal/version"

  # Without cgo, the 1Password desktop app integration is stubbed out.
  CGO_ENABLED=1 ego build -trimpath \
    -ldflags \
    "-s -w -X ${v}.version=${PV} -X ${v}.commit=${VERSION_GIT_HASH} -X ${v}.date=$(date "+%Y-%m-%dT%H:%M:%SZ") -X ${v}.builtBy=ebuild -X ${v}.treeState=clean" \
    ./cmd/op-ssh-agent
}

src_install() {
  dobin op-ssh-agent

  sed -i "s|@BIN@|${EPREFIX}/usr/bin/op-ssh-agent|" contrib/systemd/op-ssh-agent.service || die
  systemd_douserunit contrib/systemd/op-ssh-agent.service
}
