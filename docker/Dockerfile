FROM ubuntu:24.04

ARG DESKTOP_ENVIRONMENT_GITHUB_USER
ARG DESKTOP_ENVIRONMENT_SOURCE_HOME
ARG DESKTOP_ENVIRONMENT_SOURCE_CBONSAI
ARG DESKTOP_ENVIRONMENT_SOURCE_DESKTOP_ENVIRONMENT
ARG DESKTOP_ENVIRONMENT_SOURCE_DMENU
ARG DESKTOP_ENVIRONMENT_SOURCE_DNCLI
ARG DESKTOP_ENVIRONMENT_SOURCE_DUNST
ARG DESKTOP_ENVIRONMENT_SOURCE_FASTFETCH
ARG DESKTOP_ENVIRONMENT_SOURCE_GIT
ARG DESKTOP_ENVIRONMENT_SOURCE_GOTOP
ARG DESKTOP_ENVIRONMENT_SOURCE_GPING
ARG DESKTOP_ENVIRONMENT_SOURCE_GSIMPLECAL
ARG DESKTOP_ENVIRONMENT_SOURCE_HERMES_AGENT
ARG DESKTOP_ENVIRONMENT_SOURCE_I3
ARG DESKTOP_ENVIRONMENT_SOURCE_I3BLOCKS
ARG DESKTOP_ENVIRONMENT_SOURCE_I3LOCK
ARG DESKTOP_ENVIRONMENT_SOURCE_JUMP
ARG DESKTOP_ENVIRONMENT_SOURCE_NCMPCPP
ARG DESKTOP_ENVIRONMENT_SOURCE_NOVNC
ARG DESKTOP_ENVIRONMENT_SOURCE_PCMANFM
ARG DESKTOP_ENVIRONMENT_SOURCE_PICOM
ARG DESKTOP_ENVIRONMENT_SOURCE_PYWAL
ARG DESKTOP_ENVIRONMENT_SOURCE_QJACKCTL
ARG DESKTOP_ENVIRONMENT_SOURCE_QPWGRAPH
ARG DESKTOP_ENVIRONMENT_SOURCE_QT5CT
ARG DESKTOP_ENVIRONMENT_SOURCE_T3CODE
ARG DESKTOP_ENVIRONMENT_SOURCE_TMUX
ARG DESKTOP_ENVIRONMENT_SOURCE_VCSH
ARG DESKTOP_ENVIRONMENT_SOURCE_VSCODE_WAL
ARG DESKTOP_ENVIRONMENT_SOURCE_WAL_CHROME_EXTENSION
ARG DESKTOP_ENVIRONMENT_SOURCE_WALOGRAM
ARG DESKTOP_ENVIRONMENT_SOURCE_WARNAI
ARG DESKTOP_ENVIRONMENT_SOURCE_WHATFILES
ARG DESKTOP_ENVIRONMENT_SOURCE_XWINWRAP
ARG DESKTOP_ENVIRONMENT_USER

ENV DESKTOP_ENVIRONMENT_SOURCE_HOME=$DESKTOP_ENVIRONMENT_SOURCE_HOME
ENV DESKTOP_ENVIRONMENT_SOURCE_CBONSAI=$DESKTOP_ENVIRONMENT_SOURCE_CBONSAI
ENV DESKTOP_ENVIRONMENT_SOURCE_DESKTOP_ENVIRONMENT=$DESKTOP_ENVIRONMENT_SOURCE_DESKTOP_ENVIRONMENT
ENV DESKTOP_ENVIRONMENT_SOURCE_DMENU=$DESKTOP_ENVIRONMENT_SOURCE_DMENU
ENV DESKTOP_ENVIRONMENT_SOURCE_DNCLI=$DESKTOP_ENVIRONMENT_SOURCE_DNCLI
ENV DESKTOP_ENVIRONMENT_SOURCE_DUNST=$DESKTOP_ENVIRONMENT_SOURCE_DUNST
ENV DESKTOP_ENVIRONMENT_SOURCE_FASTFETCH=$DESKTOP_ENVIRONMENT_SOURCE_FASTFETCH
ENV DESKTOP_ENVIRONMENT_SOURCE_GIT=$DESKTOP_ENVIRONMENT_SOURCE_GIT
ENV DESKTOP_ENVIRONMENT_SOURCE_GOTOP=$DESKTOP_ENVIRONMENT_SOURCE_GOTOP
ENV DESKTOP_ENVIRONMENT_SOURCE_GPING=$DESKTOP_ENVIRONMENT_SOURCE_GPING
ENV DESKTOP_ENVIRONMENT_SOURCE_GSIMPLECAL=$DESKTOP_ENVIRONMENT_SOURCE_GSIMPLECAL
ENV DESKTOP_ENVIRONMENT_SOURCE_HERMES_AGENT=$DESKTOP_ENVIRONMENT_SOURCE_HERMES_AGENT
ENV DESKTOP_ENVIRONMENT_SOURCE_I3=$DESKTOP_ENVIRONMENT_SOURCE_I3
ENV DESKTOP_ENVIRONMENT_SOURCE_I3BLOCKS=$DESKTOP_ENVIRONMENT_SOURCE_I3BLOCKS
ENV DESKTOP_ENVIRONMENT_SOURCE_I3LOCK=$DESKTOP_ENVIRONMENT_SOURCE_I3LOCK
ENV DESKTOP_ENVIRONMENT_SOURCE_JUMP=$DESKTOP_ENVIRONMENT_SOURCE_JUMP
ENV DESKTOP_ENVIRONMENT_SOURCE_NCMPCPP=$DESKTOP_ENVIRONMENT_SOURCE_NCMPCPP
ENV DESKTOP_ENVIRONMENT_SOURCE_NOVNC=$DESKTOP_ENVIRONMENT_SOURCE_NOVNC
ENV DESKTOP_ENVIRONMENT_SOURCE_PCMANFM=$DESKTOP_ENVIRONMENT_SOURCE_PCMANFM
ENV DESKTOP_ENVIRONMENT_SOURCE_PICOM=$DESKTOP_ENVIRONMENT_SOURCE_PICOM
ENV DESKTOP_ENVIRONMENT_SOURCE_PYWAL=$DESKTOP_ENVIRONMENT_SOURCE_PYWAL
ENV DESKTOP_ENVIRONMENT_SOURCE_QJACKCTL=$DESKTOP_ENVIRONMENT_SOURCE_QJACKCTL
ENV DESKTOP_ENVIRONMENT_SOURCE_QPWGRAPH=$DESKTOP_ENVIRONMENT_SOURCE_QPWGRAPH
ENV DESKTOP_ENVIRONMENT_SOURCE_QT5CT=$DESKTOP_ENVIRONMENT_SOURCE_QT5CT
ENV DESKTOP_ENVIRONMENT_SOURCE_T3CODE=$DESKTOP_ENVIRONMENT_SOURCE_T3CODE
ENV DESKTOP_ENVIRONMENT_SOURCE_TMUX=$DESKTOP_ENVIRONMENT_SOURCE_TMUX
ENV DESKTOP_ENVIRONMENT_SOURCE_VCSH=$DESKTOP_ENVIRONMENT_SOURCE_VCSH
ENV DESKTOP_ENVIRONMENT_SOURCE_VSCODE_WAL=$DESKTOP_ENVIRONMENT_SOURCE_VSCODE_WAL
ENV DESKTOP_ENVIRONMENT_SOURCE_WAL_CHROME_EXTENSION=$DESKTOP_ENVIRONMENT_SOURCE_WAL_CHROME_EXTENSION
ENV DESKTOP_ENVIRONMENT_SOURCE_WALOGRAM=$DESKTOP_ENVIRONMENT_SOURCE_WALOGRAM
ENV DESKTOP_ENVIRONMENT_SOURCE_WARNAI=$DESKTOP_ENVIRONMENT_SOURCE_WARNAI
ENV DESKTOP_ENVIRONMENT_SOURCE_WHATFILES=$DESKTOP_ENVIRONMENT_SOURCE_WHATFILES
ENV DESKTOP_ENVIRONMENT_SOURCE_XWINWRAP=$DESKTOP_ENVIRONMENT_SOURCE_XWINWRAP
ENV DESKTOP_ENVIRONMENT_USER=$DESKTOP_ENVIRONMENT_USER

ENV EDITOR=nano
ENV LC_ALL=en_US.UTF-8
ENV SHELL=/bin/zsh
ENV TERM=xterm-256color
ENV TZ=Australia/Sydney
ENV USER=$DESKTOP_ENVIRONMENT_USER

ENV HOME=/home/$USER

# Use au apt mirror
RUN sed -i 's#archive\.ubuntu\.com#au.archive.ubuntu.com#g' /etc/apt/sources.list.d/ubuntu.sources

# Install nala
RUN apt-get update -qq && \
  DEBIAN_FRONTEND=noninteractive apt-get install -qq nala && \
  sed -i 's/^assume_yes =.*/assume_yes = true/' /etc/nala/nala.conf && \
  printf '\n\n%s' 'parallel_downloads = 16' >> /etc/nala/nala.conf

# Install sudo
RUN nala update && \
  nala install sudo

# Configure password-less sudo for the sudo group
RUN echo '%sudo ALL=(ALL) NOPASSWD:ALL' >/etc/sudoers

# Create a non-root user for safe operation
RUN groupadd --system i2c && \
  groupadd --system input && \
  userdel -r ubuntu && \
  useradd \
  --create-home \
  --groups audio,i2c,input,shadow,sudo,tty,video \
  --shell /usr/bin/zsh \
  $USER && \
  runuser -u $USER -- touch $HOME/.hushlogin

# Set non-root user password
RUN --mount=type=secret,id=user_password \
  sed -i "s;^$USER:[^:]*;$USER:$(cat /run/secrets/user_password);" /etc/shadow

# Take ownership of desktop environment application source root
RUN chown -R $USER:$USER $DESKTOP_ENVIRONMENT_SOURCE_HOME

# Become desktop environment user
USER $USER
WORKDIR $HOME

# Install aria2
RUN sudo nala update && \
  sudo nala install aria2 && \
  mkdir -p $HOME/.config/aria2 && \
  printf '%s\n' \
    'quiet=true' \
    'max-connection-per-server=10' \
    'min-split-size=1M' \
    > $HOME/.config/aria2/aria2.conf

# Restore minimized distribution content e.g. man pages
RUN sudo nala update && \
  sudo nala install unminimize && \
  yes | sudo unminimize

# Install locales and timezone data
RUN sudo nala update && \
  sudo nala install \
  locales \
  tzdata

# Generate locales
RUN sudo locale-gen $LC_ALL && \
  sudo update-locale LC_ALL=$LC_ALL && \
  sudo dpkg-reconfigure --frontend=noninteractive locales

# Set timezone
RUN sudo ln -snf /usr/share/zoneinfo/$TZ /etc/localtime && \
  echo $TZ | sudo tee /etc/timezone >/dev/null

# Upgrade base system
RUN sudo nala upgrade -y

# Purge systemd-resolved so resolv.conf is used directly
RUN sudo nala purge systemd-resolved

# Install desktop environment core utilities
RUN sudo nala update && \
  sudo env DEBIAN_FRONTEND=noninteractive nala install --no-install-recommends \
  acpi \
  alsa-base \
  alsa-utils \
  apt-file \
  apt-utils \
  arandr \
  asciinema \
  autoconf \
  automake \
  bat \
  bc \
  build-essential \
  cava \
  cmake \
  cmatrix \
  colorized-logs \
  copyq \
  curl \
  dbus-x11 \
  ddcutil \
  dialog \
  dnsmasq \
  dnsutils \
  dput \
  ethtool \
  feh \
  ffmpeg \
  figlet \
  file \
  fonts-noto-color-emoji \
  g++ \
  gcc \
  gdb \
  gimp \
  git \
  git-lfs \
  gnupg2 \
  gnuplot \
  golang-go \
  grc \
  htop \
  id3v2 \
  iftop \
  imv \
  initramfs-tools \
  inotify-tools \
  iputils-ping \
  jackd2 \
  jq \
  kbd \
  keychain \
  ksnip \
  libappindicator3-dev \
  libasound2-dev \
  libasound2-plugins \
  libgtk-3-0t64 \
  libnotify-bin \
  libnss3-tools \
  librsvg2-common \
  libsecret-1-0 \
  libssl-dev \
  libterm-readkey-perl \
  lsb-release \
  lsof \
  maim \
  make \
  man-db \
  manpages \
  mesa-utils \
  mesa-vulkan-drivers \
  mpc \
  mpd \
  mpv \
  nano \
  nasm \
  ncat \
  ncdu \
  ncurses-term \
  neovim \
  net-tools \
  netcat-openbsd \
  nmap \
  numlockx \
  nvtop \
  openssl \
  openvpn \
  pavucontrol-qt \
  pciutils \
  perl \
  pkg-config \
  psmisc \
  pulseaudio-utils \
  pulsemixer \
  python3 \
  python3-libtmux \
  python3-xlib \
  ranger \
  redshift \
  ripgrep \
  ruby \
  scrot \
  slop \
  socat \
  software-properties-common \
  ssh \
  sshpass \
  strace \
  stress \
  sudo \
  sxiv \
  tig \
  tigervnc-scraping-server \
  tigervnc-standalone-server \
  tini \
  transmission-cli \
  transmission-common \
  transmission-daemon \
  tree \
  unclutter-xfixes \
  unrar \
  unzip \
  usbutils \
  vim \
  wdiff \
  wget \
  wireplumber \
  wmctrl \
  x2x \
  xauth \
  xautolock \
  xclip \
  xcvt \
  xdg-user-dirs \
  xdotool \
  xinit \
  xinput \
  xorg \
  xsel \
  xserver-xorg \
  xserver-xorg-legacy \
  xsettingsd \
  xterm \
  yq \
  yt-dlp \
  zathura \
  zip \
  zsh && \
  sudo apt-file update

# If the CACHEBUST_APPS build arg is supplied, rebuild from apps onwards
ARG CACHEBUST_APPS
RUN echo 'Building from apps onwards...'

# Install rust
RUN curl -fsSL -o rustup.sh https://sh.rustup.rs && \
  sh rustup.sh --default-toolchain nightly --no-modify-path --profile minimal --yes && \
  rm rustup.sh && \
  sudo ln --symbolic $HOME/.cargo/bin/cargo /usr/local/bin && \
  sudo ln --symbolic $HOME/.cargo/bin/rustc /usr/local/bin && \
  sudo ln --symbolic $HOME/.cargo/bin/rustup /usr/local/bin

# Install uv
RUN curl -fsSL https://astral.sh/uv/install.sh | sudo env UV_UNMANAGED_INSTALL=/usr/local/bin sh

# Install alacritty
RUN curl -fsSL https://github.com/ayosec/alacritty/releases/latest/download/alacritty-linux-x86_64.gz | \
  gunzip | sudo tee /usr/local/bin/alacritty >/dev/null && \
  sudo chmod +x /usr/local/bin/alacritty

# Install antigravity
RUN curl -fsSL https://antigravity.google/cli/install.sh | bash

# Install arc
RUN git clone --depth 100 https://github.com/jm33-m0/arc && \
  sudo go build -C arc/v2/cmd/arc -o /usr/local/bin/arc && \
  rm -rf arc

# Install ardour
RUN sudo nala update && \
  sudo nala install a2jmidid ardour

# Install autorandr
RUN uv tool install autorandr

# Install btm
RUN LATEST=$(curl -fsSLI -o /dev/null -w '%{url_effective}' https://github.com/ClementTsang/bottom/releases/latest | xargs basename) && \
  aria2c -o btm.deb https://github.com/ClementTsang/bottom/releases/download/${LATEST}/bottom_${LATEST}-1_amd64.deb && \
  sudo nala install ./btm.deb && \
  rm btm.deb

# Install btop
RUN sudo nala update && \
  sudo nala install g++-14 && \
  git clone --depth 100 https://github.com/aristocratos/btop.git $DESKTOP_ENVIRONMENT_SOURCE_HOME/btop && \
  cd $DESKTOP_ENVIRONMENT_SOURCE_HOME/btop && \
  make CXX=g++-14 -j$(nproc) && \
  sudo make install

# Install bun
RUN curl -fsSL https://bun.sh/install | bash

# Install cbonsai
RUN sudo nala update && \
  sudo nala install libncurses-dev && \
  git clone --depth 100 https://gitlab.com/jallbrit/cbonsai $DESKTOP_ENVIRONMENT_SOURCE_CBONSAI && \
  cd $DESKTOP_ENVIRONMENT_SOURCE_CBONSAI && \
  sudo make install

# Install claude code
RUN curl -fsSL https://claude.ai/install.sh | bash

# Install cloudflare
RUN aria2c -o cloudflare.deb https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-amd64.deb && \
  sudo nala install ./cloudflare.deb && \
  rm cloudflare.deb

# Install cursor
RUN curl -fsSL https://downloads.cursor.com/keys/anysphere.asc | gpg --dearmor | sudo tee /etc/apt/keyrings/cursor.gpg >/dev/null && \
  echo 'deb [arch=amd64 signed-by=/etc/apt/keyrings/cursor.gpg] https://downloads.cursor.com/aptrepo stable main' | sudo tee /etc/apt/sources.list.d/cursor.list >/dev/null && \
  sudo nala update && \
  sudo nala install cursor

# Install wal chrome extension
RUN git clone --depth 100 https://github.com/sabrehagen/wal-chrome-extension $DESKTOP_ENVIRONMENT_SOURCE_WAL_CHROME_EXTENSION

# Install discord
RUN aria2c --header='User-Agent: Mozilla/5.0' --header='Referer: https://discord.com/' -o discord.deb 'https://discord.com/api/download?platform=linux&format=deb' && \
  sudo nala install ./discord.deb && \
  rm discord.deb

# Install dive
RUN LATEST=$(curl -fsSLI -o /dev/null -w '%{url_effective}' https://github.com/wagoodman/dive/releases/latest | xargs basename) && \
  aria2c -o dive.deb https://github.com/wagoodman/dive/releases/download/${LATEST}/dive_${LATEST#v}_linux_amd64.deb && \
  sudo nala install ./dive.deb && \
  rm dive.deb

# Install dmenu
RUN sudo nala update && \
  sudo nala install libfontconfig1-dev libfreetype-dev libx11-dev libxft-dev libxinerama-dev && \
  git clone --depth 100 https://github.com/sabrehagen/dmenu $DESKTOP_ENVIRONMENT_SOURCE_DMENU && \
  cd $DESKTOP_ENVIRONMENT_SOURCE_DMENU && \
  sudo make install

# Install dncli
RUN sudo nala update && \
  sudo nala install qtbase5-dev && \
  git clone --depth 100 https://github.com/Nohac/dncli $DESKTOP_ENVIRONMENT_SOURCE_DNCLI && \
  cd $DESKTOP_ENVIRONMENT_SOURCE_DNCLI && \
  qmake && \
  make -j$(nproc) && \
  sudo install dncli /usr/local/bin/drag

# Install docker
RUN CODENAME=$(. /etc/os-release && echo $VERSION_CODENAME) && \
  curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo tee /etc/apt/keyrings/docker.asc >/dev/null && \
  echo "deb [arch=amd64 signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu ${CODENAME} stable" | sudo tee /etc/apt/sources.list.d/docker.list >/dev/null && \
  sudo nala update && \
  sudo nala install docker-buildx-plugin docker-ce-cli docker-compose-plugin

# Install dra
RUN LATEST=$(curl -fsSLI -o /dev/null -w '%{url_effective}' https://github.com/devmatteini/dra/releases/latest | xargs basename) && \
  aria2c -o dra.deb https://github.com/devmatteini/dra/releases/download/${LATEST}/dra_${LATEST}-1_amd64.deb && \
  sudo nala install ./dra.deb && \
  rm dra.deb

# Install dunst
RUN sudo nala update && \
  sudo nala install libxss-dev && \
  git clone --depth 100 https://github.com/sabrehagen/dunst $DESKTOP_ENVIRONMENT_SOURCE_DUNST && \
  cd $DESKTOP_ENVIRONMENT_SOURCE_DUNST && \
  make DUNSTIFY=0 WAYLAND=0 -j$(nproc) all && \
  sudo make DUNSTIFY=0 WAYLAND=0 install

# Install elecwhat
RUN LATEST=$(curl -fsSLI -o /dev/null -w '%{url_effective}' https://github.com/piec/elecwhat/releases/latest | xargs basename) && \
  aria2c -o elecwhat.deb https://github.com/piec/elecwhat/releases/download/${LATEST}/elecwhat_${LATEST#v}_amd64.deb && \
  sudo nala install ./elecwhat.deb && \
  rm elecwhat.deb

# Install eza
RUN curl -fsSL https://github.com/eza-community/eza/releases/latest/download/eza_x86_64-unknown-linux-gnu.tar.gz | \
  sudo tar -C /usr/local/bin -xzf -

# Install fastfetch
RUN git clone --depth 100 https://github.com/fastfetch-cli/fastfetch $DESKTOP_ENVIRONMENT_SOURCE_FASTFETCH && \
  cmake -S $DESKTOP_ENVIRONMENT_SOURCE_FASTFETCH -B $DESKTOP_ENVIRONMENT_SOURCE_FASTFETCH/build -DCMAKE_BUILD_TYPE=Release && \
  cmake --build $DESKTOP_ENVIRONMENT_SOURCE_FASTFETCH/build --parallel $(nproc) --target fastfetch && \
  sudo install $DESKTOP_ENVIRONMENT_SOURCE_FASTFETCH/build/fastfetch /usr/local/bin

# Install fd
RUN LATEST=$(curl -fsSLI -o /dev/null -w '%{url_effective}' https://github.com/sharkdp/fd/releases/latest | xargs basename) && \
  curl -fsSL https://github.com/sharkdp/fd/releases/download/${LATEST}/fd-${LATEST}-x86_64-unknown-linux-gnu.tar.gz | \
  sudo tar -xz --strip-components=1 -C /usr/local/bin fd-${LATEST}-x86_64-unknown-linux-gnu/fd

# Install fontawesome
RUN aria2c -o fontawesome.zip https://github.com/FortAwesome/Font-Awesome/releases/download/5.15.4/fontawesome-free-5.15.4-desktop.zip && \
  sudo mkdir -p /usr/share/fonts/opentype/font-awesome-5 && \
  unzip -p fontawesome.zip 'fontawesome-free-5.15.4-desktop/otfs/Font Awesome 5 Brands-Regular-400.otf' | sudo tee /usr/share/fonts/opentype/font-awesome-5/brands.otf >/dev/null && \
  rm fontawesome.zip && \
  sudo aria2c --dir /usr/share/fonts/opentype/font-awesome-5 -o solid-thin-25.otf https://github.com/sabrehagen/fontawesome-thin/releases/download/v1/FA5-Solid-Thin-25.otf

# Install fzf
RUN LATEST=$(curl -fsSLI -o /dev/null -w '%{url_effective}' https://github.com/junegunn/fzf/releases/latest | xargs basename) && \
  curl -fsSL https://github.com/junegunn/fzf/releases/download/${LATEST}/fzf-${LATEST#v}-linux_amd64.tar.gz | sudo tar -xz -C /usr/local/bin

# Install gh
RUN curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | sudo dd of=/usr/share/keyrings/githubcli-archive-keyring.gpg && \
  sudo chmod go+r /usr/share/keyrings/githubcli-archive-keyring.gpg && \
  echo 'deb [arch=amd64 signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main' | sudo tee /etc/apt/sources.list.d/github-cli.list && \
  sudo nala update && \
  sudo nala install gh

# Install git
RUN sudo nala update && \
  sudo nala install gettext libauthen-sasl-perl libcgi-pm-perl libcurl4-gnutls-dev libdbd-sqlite3-perl libemail-valid-perl liberror-perl libexpat-dev libio-pty-perl libio-socket-ssl-perl libnet-smtp-ssl-perl libpcre2-dev libsecret-1-dev libssl-dev tcl tk zlib1g-dev && \
  git clone --depth 50 https://github.com/sabrehagen/git $DESKTOP_ENVIRONMENT_SOURCE_GIT && \
  cd $DESKTOP_ENVIRONMENT_SOURCE_GIT && \
  make configure && \
  ./configure --prefix=/usr --sysconfdir=/etc && \
  make -j$(nproc) && \
  sudo make install && \
  sudo install git /usr/local/bin && \
  sudo touch /etc/gitconfig && \
  sudo git config --system init.defaultBranch master

# Install github actions runner
RUN LATEST=$(curl -fsSLI -o /dev/null -w '%{url_effective}' https://github.com/actions/runner/releases/latest | xargs basename) && \
  mkdir $DESKTOP_ENVIRONMENT_SOURCE_HOME/github-actions-runner && \
  aria2c -o actions-runner.tar.gz https://github.com/actions/runner/releases/download/${LATEST}/actions-runner-linux-x64-${LATEST#v}.tar.gz && \
  tar -C $DESKTOP_ENVIRONMENT_SOURCE_HOME/github-actions-runner -xzf actions-runner.tar.gz && \
  rm actions-runner.tar.gz

# Install gnome-keyring
RUN sudo nala update && \
  sudo nala install gnome-keyring libsecret-tools --no-install-recommends

# Install gotop
RUN git clone --depth 100 https://github.com/sabrehagen/gotop $DESKTOP_ENVIRONMENT_SOURCE_GOTOP && \
  cd $DESKTOP_ENVIRONMENT_SOURCE_GOTOP && \
  VERSION="$(git tag -l --sort=-v:refname | sed 's/v\([^-].*\)/\1/g' | head -1 | tr -d '-' ).$(git describe --long --tags | sed 's/\([^-].*\)-\([0-9]*\)-\(g.*\)/r\2.\3/g' | tr -d '-')" && \
  DATE=$(date +%Y%m%dT%H%M%S) && \
  go build -o gotop -ldflags "-X main.Version=v$VERSION -X main.BuildDate=$DATE" ./cmd/gotop && \
  sudo install gotop /usr/local/bin

# Install gping
RUN git clone --depth 100 https://github.com/orf/gping $DESKTOP_ENVIRONMENT_SOURCE_GPING && \
  cd $DESKTOP_ENVIRONMENT_SOURCE_GPING && \
  cargo install --locked --path gping && \
  sudo install target/release/gping /usr/local/bin && \
  cargo clean

# Install gsimplecal
RUN sudo nala update && \
  sudo nala install libgtk2.0-dev libglib2.0-dev && \
  git clone --depth 100 https://github.com/dmedvinsky/gsimplecal $DESKTOP_ENVIRONMENT_SOURCE_GSIMPLECAL && \
  cd $DESKTOP_ENVIRONMENT_SOURCE_GSIMPLECAL && \
  ./autogen.sh && \
  ./configure --enable-gtk2 && \
  make -j$(nproc) && \
  sudo make install

# Install gtk-theme-switch
RUN sudo nala update && \
  sudo nala install libgtk2.0-dev && \
  git clone --depth 1 https://github.com/sabrehagen/gtk-theme-switch $DESKTOP_ENVIRONMENT_SOURCE_HOME/gtk-theme-switch && \
  cd $DESKTOP_ENVIRONMENT_SOURCE_HOME/gtk-theme-switch && \
  make -j$(nproc) && \
  sudo install --mode 755 switch2 /usr/local/bin/gtk-theme-switch2

# Install handy
RUN sudo nala update && \
  sudo nala install libgtk-layer-shell0 libopenblas0 libwebkit2gtk-4.1-0 && \
  LATEST=$(curl -fsSLI -o /dev/null -w '%{url_effective}' https://github.com/cjpais/Handy/releases/latest | xargs basename) && \
  aria2c -o handy.deb https://github.com/cjpais/Handy/releases/download/${LATEST}/Handy_${LATEST#v}_amd64.deb && \
  sudo nala install ./handy.deb && \
  rm handy.deb

# Install hermes-agent
RUN sudo nala update && \
  sudo env DEBIAN_FRONTEND=noninteractive nala install --no-install-recommends xfce4-panel xfce4-settings xfce4-terminal xfdesktop4 xfwm4 && \
  curl -fsSL https://raw.githubusercontent.com/nousresearch/hermes-agent/main/scripts/install.sh | \
  HERMES_INSTALL_DIR=$DESKTOP_ENVIRONMENT_SOURCE_HERMES_AGENT bash -s -- --skip-setup --include-desktop && \
  rm -f $HOME/.zshrc $HOME/.zprofile

# Install i3
RUN sudo nala update && \
  sudo nala install libanyevent-perl libev-dev libpango1.0-dev libstartup-notification0-dev libxcb-cursor-dev libxcb-icccm4-dev libxcb-keysyms1-dev libxcb-randr0-dev libxcb-shape0-dev libxcb-util0-dev libxcb-xinerama0-dev libxcb-xkb-dev libxcb-xrm-dev libxcb-xrm0 libxcb1-dev libxkbcommon-dev libxkbcommon-x11-dev libyajl-dev meson ninja-build && \
  git clone --depth 100 --branch next https://github.com/sabrehagen/i3 $DESKTOP_ENVIRONMENT_SOURCE_I3 && \
  cd $DESKTOP_ENVIRONMENT_SOURCE_I3 && \
  mkdir build && \
  meson setup build && \
  meson compile -C build && \
  sudo meson install -C build && \
  cd AnyEvent-I3 && \
  perl Makefile.PL && \
  make -j$(nproc) && \
  sudo make install

# Install i3 extras
RUN sudo nala update && \
  sudo nala install python3-i3ipc && \
  uv tool install i3-resurrect && \
  uv tool install i3altlayout && \
  uv tool install git+https://github.com/sabrehagen/i3-workspace-names-daemon

# Install i3-focus-last
RUN git clone --depth 100 https://github.com/s-urbaniak/i3-focus-last $HOME/.config/i3/i3-focus-last && \
  cd $HOME/.config/i3/i3-focus-last && \
  go install

# Install i3blocks
RUN git clone --depth 100 https://github.com/vivien/i3blocks $DESKTOP_ENVIRONMENT_SOURCE_I3BLOCKS && \
  cd $DESKTOP_ENVIRONMENT_SOURCE_I3BLOCKS && \
  ./autogen.sh && \
  ./configure && \
  make -j$(nproc) && \
  sudo make install

# Install i3lock
RUN sudo nala update && \
  sudo nala install libcairo2-dev libfontconfig1-dev libgif-dev libjpeg-dev libpam0g-dev libx11-xcb-dev libxcb-composite0-dev && \
  git clone --depth 100 https://github.com/sabrehagen/i3lock-color $DESKTOP_ENVIRONMENT_SOURCE_I3LOCK && \
  cd $DESKTOP_ENVIRONMENT_SOURCE_I3LOCK && \
  ./build.sh && \
  cd build && \
  sudo make install

# Install jump
RUN git clone --depth 100 https://github.com/gsamokovarov/jump $DESKTOP_ENVIRONMENT_SOURCE_JUMP && \
  cd $DESKTOP_ENVIRONMENT_SOURCE_JUMP && \
  go build -o jump && \
  sudo install jump /usr/local/bin

# Install kdenlive
RUN sudo nala update && \
  sudo nala install frei0r-plugins kde-style-breeze kdenlive knewstuff-dialog mediainfo --no-install-recommends

# Install monitoring
RUN curl -fsSL https://apt.grafana.com/gpg-full.key | sudo tee /etc/apt/keyrings/grafana.asc >/dev/null && \
  echo 'deb [arch=amd64 signed-by=/etc/apt/keyrings/grafana.asc] https://apt.grafana.com stable main' | sudo tee /etc/apt/sources.list.d/grafana.list >/dev/null && \
  sudo nala update && \
  sudo nala install clang grafana libbpf-dev && \
  sudo mkdir -p /usr/local/lib/ebpf-exporter && \
  curl -fsSL https://raw.githubusercontent.com/sabrehagen/dotfiles-monitoring/master/.config/monitoring/ebpf-exporter/process-net.bpf.c -o /tmp/process-net.bpf.c && \
  sudo clang -O2 -g -target bpf -D__TARGET_ARCH_x86 -I/usr/include/x86_64-linux-gnu -c /tmp/process-net.bpf.c -o /usr/local/lib/ebpf-exporter/process-net.bpf.o && \
  rm /tmp/process-net.bpf.c && \
  sudo nala purge clang libbpf-dev && \
  sudo nala autoremove && \
  sudo aria2c --dir /usr/local/bin --out ebpf_exporter https://github.com/cloudflare/ebpf_exporter/releases/latest/download/ebpf_exporter.x86_64 && \
  sudo chmod +x /usr/local/bin/ebpf_exporter && \
  LATEST=$(curl -fsSLI -o /dev/null -w '%{url_effective}' https://github.com/prometheus/node_exporter/releases/latest | xargs basename) && \
  curl -fsSL https://github.com/prometheus/node_exporter/releases/download/$LATEST/node_exporter-${LATEST#v}.linux-amd64.tar.gz | \
  sudo tar --directory /usr/local/bin --extract --gzip --strip-components 1 node_exporter-${LATEST#v}.linux-amd64/node_exporter && \
  LATEST=$(curl -fsSLI -o /dev/null -w '%{url_effective}' https://github.com/utkuozdemir/nvidia_gpu_exporter/releases/latest | xargs basename) && \
  curl -fsSL https://github.com/utkuozdemir/nvidia_gpu_exporter/releases/download/$LATEST/nvidia_gpu_exporter_${LATEST#v}_linux_x86_64.tar.gz | \
  sudo tar --directory /usr/local/bin --extract --gzip nvidia_gpu_exporter && \
  LATEST=$(curl -fsSLI -o /dev/null -w '%{url_effective}' https://github.com/prometheus/prometheus/releases/latest | xargs basename) && \
  curl -fsSL https://github.com/prometheus/prometheus/releases/download/$LATEST/prometheus-${LATEST#v}.linux-amd64.tar.gz | \
  sudo tar --directory /usr/local/bin --extract --gzip --strip-components 1 prometheus-${LATEST#v}.linux-amd64/prometheus prometheus-${LATEST#v}.linux-amd64/promtool

# Install musikcube
RUN LATEST=$(curl -fsSLI -o /dev/null -w '%{url_effective}' https://github.com/clangen/musikcube/releases/latest | xargs basename) && \
  aria2c -o musikcube.deb https://github.com/clangen/musikcube/releases/download/${LATEST}/musikcube_${LATEST}_linux_x86_64.deb && \
  sudo nala install ./musikcube.deb && \
  rm musikcube.deb

# Install ncmpcpp
RUN sudo nala update && \
  sudo nala install libboost-date-time-dev libboost-filesystem-dev libboost-locale-dev libboost-program-options-dev libboost-regex-dev libboost-thread-dev libcurl4-gnutls-dev libfftw3-dev libmpdclient-dev libncursesw5-dev libreadline-dev libtag1-dev && \
  git clone --depth 100 https://github.com/ncmpcpp/ncmpcpp $DESKTOP_ENVIRONMENT_SOURCE_NCMPCPP && \
  cd $DESKTOP_ENVIRONMENT_SOURCE_NCMPCPP && \
  autoreconf -fiv && \
  CXXFLAGS='-include boost/type_traits/add_const.hpp' ./configure --prefix=/usr --enable-outputs --enable-visualizer --enable-clock --with-fftw --with-taglib --with-lto && \
  make -j$(nproc) && \
  sudo make install && \
  make clean

# Install nerd fonts
RUN aria2c -o DejaVuSansMono.zip https://github.com/ryanoasis/nerd-fonts/releases/latest/download/DejaVuSansMono.zip && \
  sudo mkdir -p /usr/share/fonts/truetype/dejavu && \
  unzip -p DejaVuSansMono.zip DejaVuSansMNerdFont-Regular.ttf | sudo tee /usr/share/fonts/truetype/dejavu/DejaVuSansMNerdFont-Regular.ttf >/dev/null && \
  unzip -p DejaVuSansMono.zip DejaVuSansMNerdFont-Bold.ttf | sudo tee /usr/share/fonts/truetype/dejavu/DejaVuSansMNerdFont-Bold.ttf >/dev/null && \
  unzip -p DejaVuSansMono.zip DejaVuSansMNerdFont-Oblique.ttf | sudo tee /usr/share/fonts/truetype/dejavu/DejaVuSansMNerdFont-Oblique.ttf >/dev/null && \
  unzip -p DejaVuSansMono.zip DejaVuSansMNerdFont-BoldOblique.ttf | sudo tee /usr/share/fonts/truetype/dejavu/DejaVuSansMNerdFont-BoldOblique.ttf >/dev/null && \
  rm DejaVuSansMono.zip && \
  sudo nala update && \
  sudo nala install fonts-noto-core

# Install ngrok
RUN curl -fsSL https://ngrok-agent.s3.amazonaws.com/ngrok.asc | sudo tee /etc/apt/keyrings/ngrok.asc >/dev/null && \
  echo 'deb [arch=amd64 signed-by=/etc/apt/keyrings/ngrok.asc] https://ngrok-agent.s3.amazonaws.com bookworm main' | sudo tee /etc/apt/sources.list.d/ngrok.list >/dev/null && \
  sudo nala update && \
  sudo nala install ngrok

# Install novnc
RUN git clone --depth 100 https://github.com/cloud-computer/noVNC.git $DESKTOP_ENVIRONMENT_SOURCE_NOVNC && \
  git clone --depth 100 https://github.com/novnc/websockify $DESKTOP_ENVIRONMENT_SOURCE_NOVNC/utils/websockify

ARG NVIDIA_DRIVER_VERSION
# Install nvidia driver
RUN sudo nala update && \
  sudo nala install nvidia-prime && \
  VERSION=${NVIDIA_DRIVER_VERSION:-$(curl -fsSL https://download.nvidia.com/XFree86/Linux-x86_64/latest.txt | awk '{print $1}')} && \
  aria2c -o nvidia.run https://download.nvidia.com/XFree86/Linux-x86_64/${VERSION}/NVIDIA-Linux-x86_64-${VERSION}.run && \
  chmod +x nvidia.run && \
  sudo ./nvidia.run --no-kernel-modules --silent && \
  rm nvidia.run

# Install nviwatch
RUN cargo install nviwatch

# Install nvm
RUN LATEST=$(curl -fsSLI -o /dev/null -w '%{url_effective}' https://github.com/nvm-sh/nvm/releases/latest | xargs basename) && \
  curl -fsSL https://raw.githubusercontent.com/nvm-sh/nvm/${LATEST}/install.sh | PROFILE=/dev/null bash && \
  bash -c '. $HOME/.nvm/nvm.sh && nvm install --lts' && \
  ln -s $HOME/.nvm/versions/node/* $HOME/.nvm/current
ENV PATH=$HOME/.nvm/current/bin:$PATH

# Install obs-studio
RUN sudo nala update && \
  sudo nala install obs-studio python3-websockets v4l-utils

# Install omp
RUN curl -fsSL https://omp.sh/install | sh

# Install op
RUN curl -fsSL https://downloads.1password.com/linux/keys/1password.asc | sudo gpg --dearmor --output /usr/share/keyrings/1password-archive-keyring.gpg && \
  echo 'deb [arch=amd64 signed-by=/usr/share/keyrings/1password-archive-keyring.gpg] https://downloads.1password.com/linux/debian/amd64 stable main' | sudo tee /etc/apt/sources.list.d/1password.list && \
  sudo mkdir -p /etc/debsig/policies/AC2D62742012EA22 /usr/share/debsig/keyrings/AC2D62742012EA22 && \
  curl -fsSL https://downloads.1password.com/linux/debian/debsig/1password.pol | sudo tee /etc/debsig/policies/AC2D62742012EA22/1password.pol && \
  curl -fsSL https://downloads.1password.com/linux/keys/1password.asc | sudo gpg --dearmor --output /usr/share/debsig/keyrings/AC2D62742012EA22/debsig.gpg && \
  sudo nala update && \
  sudo nala install 1password-cli

# Install oxker
RUN curl -fsSL https://github.com/mrjackwills/oxker/releases/latest/download/oxker_linux_x86_64.tar.gz | \
  sudo tar -C /usr/local/bin -xzf - oxker

# Install pcmanfm
RUN sudo nala update && \
  sudo nala install intltool libfm-gtk3-dev libgtk-3-dev && \
  git clone --depth 100 https://github.com/lxde/pcmanfm $DESKTOP_ENVIRONMENT_SOURCE_PCMANFM && \
  cd $DESKTOP_ENVIRONMENT_SOURCE_PCMANFM && \
  ./autogen.sh && \
  ./configure --disable-nls --prefix=/usr --sysconfdir=/etc --with-gtk=3 && \
  make -j$(nproc) && \
  sudo make install

# Install picom
RUN sudo nala update && \
  sudo nala install libconfig-dev libdbus-1-dev libegl-dev libepoxy-dev libev-dev libgl-dev libpcre2-dev libpixman-1-dev libx11-xcb-dev libxcb1-dev libxcb-composite0-dev libxcb-damage0-dev libxcb-dpms0-dev libxcb-glx0-dev libxcb-image0-dev libxcb-present-dev libxcb-randr0-dev libxcb-render0-dev libxcb-render-util0-dev libxcb-shape0-dev libxcb-util-dev libxcb-xfixes0-dev libxext-dev meson ninja-build uthash-dev && \
  git clone --depth 100 https://github.com/yshui/picom $DESKTOP_ENVIRONMENT_SOURCE_PICOM && \
  cd $DESKTOP_ENVIRONMENT_SOURCE_PICOM && \
  meson setup --buildtype=release build && \
  ninja -C build && \
  sudo install build/src/picom /usr/local/bin

# Install pipewire
RUN sudo nala update && \
  sudo nala install pipewire pipewire-alsa pipewire-jack pipewire-pulse && \
  echo /usr/lib/x86_64-linux-gnu/pipewire-0.3/jack | sudo tee /etc/ld.so.conf.d/pipewire-jack.conf >/dev/null && \
  sudo ldconfig

# Install pywal
RUN git clone --depth 100 https://github.com/sabrehagen/pywal $DESKTOP_ENVIRONMENT_SOURCE_PYWAL && \
  uv tool install $DESKTOP_ENVIRONMENT_SOURCE_PYWAL

# Install qhints-rs
RUN sudo curl -fsSL -o /usr/local/bin/qhints-rs https://github.com/smllb/qhints-rs/releases/latest/download/qhints-rs && \
  sudo chmod +x /usr/local/bin/qhints-rs

# Install qjackctl
RUN sudo nala update && \
  sudo nala install libasound2-dev libjack-jackd2-dev libqt5svg5-dev portaudio19-dev qtbase5-dev qttools5-dev && \
  git clone --depth 100 https://github.com/rncbc/qjackctl $DESKTOP_ENVIRONMENT_SOURCE_QJACKCTL && \
  cd $DESKTOP_ENVIRONMENT_SOURCE_QJACKCTL && \
  cmake -DCMAKE_BUILD_TYPE=Release -B build && \
  cmake --build build --parallel $(nproc) && \
  sudo cmake --install build

# Install qpwgraph
RUN sudo nala update && \
  sudo nala install libasound2-dev libpipewire-0.3-dev libqt6svg6-dev libspa-0.2-dev qt6-base-dev qt6-base-dev-tools qt6-tools-dev qt6-wayland && \
  git clone --depth 100 https://github.com/rncbc/qpwgraph $DESKTOP_ENVIRONMENT_SOURCE_QPWGRAPH && \
  cmake -S $DESKTOP_ENVIRONMENT_SOURCE_QPWGRAPH -B $DESKTOP_ENVIRONMENT_SOURCE_QPWGRAPH/build -DCMAKE_BUILD_TYPE=Release && \
  cmake --build $DESKTOP_ENVIRONMENT_SOURCE_QPWGRAPH/build --parallel $(nproc) && \
  sudo cmake --install $DESKTOP_ENVIRONMENT_SOURCE_QPWGRAPH/build

# Install qt5ct
RUN sudo nala update && \
  sudo nala install qtbase5-private-dev && \
  git clone --depth 100 https://github.com/sabrehagen/qt5ct $DESKTOP_ENVIRONMENT_SOURCE_QT5CT && \
  cd $DESKTOP_ENVIRONMENT_SOURCE_QT5CT && \
  qmake && \
  make -j$(nproc) && \
  sudo make install

# Install quill
RUN aria2c --out quill-bundle.tar.gz https://github.com/sabrehagen/quill/releases/latest/download/quill-linux-x86_64-bundle.tar.gz && \
  tar --extract --file quill-bundle.tar.gz --gzip && \
  sudo quill-linux-x86_64/install.sh /usr/local && \
  rm -rf quill-bundle.tar.gz quill-linux-x86_64

# Install rclone
RUN aria2c --out rclone.deb https://downloads.rclone.org/rclone-current-linux-amd64.deb && \
  sudo nala install ./rclone.deb fuse3 && \
  rm rclone.deb && \
  echo 'user_allow_other' | sudo tee --append /etc/fuse.conf >/dev/null && \
  sudo chmod u=rw,go=r /etc/fuse.conf && \
  sudo chown root:root /etc/fuse.conf

# Install screenpipe
RUN aria2c --out screenpipe.deb https://github.com/sabrehagen/screenpipe/releases/latest/download/screenpipe_amd64.deb && \
  sudo nala install ./screenpipe.deb && \
  rm screenpipe.deb

# Install shfmt
RUN LATEST=$(curl -fsSLI -o /dev/null -w '%{url_effective}' https://github.com/mvdan/sh/releases/latest | xargs basename) && \
  sudo aria2c -d /usr/local/bin -o shfmt https://github.com/mvdan/sh/releases/download/${LATEST}/shfmt_${LATEST}_linux_amd64 && \
  sudo chmod +x /usr/local/bin/shfmt

# Install signal
RUN curl --fail --location --show-error --silent https://updates.signal.org/desktop/apt/keys.asc | sudo gpg --dearmor --output /usr/share/keyrings/signal-desktop-keyring.gpg && \
  sudo curl --fail --location --output /etc/apt/sources.list.d/signal-desktop.sources --show-error --silent https://updates.signal.org/static/desktop/apt/signal-desktop.sources && \
  sudo nala update && \
  sudo nala install signal-desktop

# Install slack
RUN curl -fsSL https://packagecloud.io/slacktechnologies/slack/gpgkey | sudo gpg --dearmor --output /etc/apt/keyrings/slack.gpg && \
  echo 'deb [arch=amd64 signed-by=/etc/apt/keyrings/slack.gpg] https://packagecloud.io/slacktechnologies/slack/debian jessie main' | sudo tee /etc/apt/sources.list.d/slack.list >/dev/null && \
  sudo nala update && \
  sudo nala install slack-desktop

# Install speedtest
RUN curl -fsSL https://packagecloud.io/ookla/speedtest-cli/gpgkey | sudo gpg --dearmor --output /etc/apt/keyrings/ookla-speedtest.gpg && \
  echo 'deb [arch=amd64 signed-by=/etc/apt/keyrings/ookla-speedtest.gpg] https://packagecloud.io/ookla/speedtest-cli/ubuntu jammy main' | sudo tee /etc/apt/sources.list.d/ookla-speedtest.list >/dev/null && \
  sudo nala update && \
  sudo nala install speedtest

# Install t3code
RUN sudo nala update && \
  sudo nala install imagemagick && \
  npm install --global pnpm && \
  git clone --depth 100 https://github.com/sabrehagen/t3code $DESKTOP_ENVIRONMENT_SOURCE_T3CODE && \
  cd $DESKTOP_ENVIRONMENT_SOURCE_T3CODE && \
  pnpm install && \
  T3CODE_DESKTOP_TARGET=deb npx vp run dist:desktop:artifact && \
  sudo nala install ./release/*.deb && \
  sudo sed -i 's/ %U/ --no-sandbox %U/' /usr/share/applications/t3code.desktop

# Install t3code-wal
RUN sudo aria2c -d /usr/local/bin -o t3code-wal https://raw.githubusercontent.com/sabrehagen/t3code-wal/main/t3code-wal && \
  sudo chmod +x /usr/local/bin/t3code-wal

# Install tailscale
RUN CODENAME=$(. /etc/os-release && echo $VERSION_CODENAME) && \
  curl -fsSL https://pkgs.tailscale.com/stable/ubuntu/${CODENAME}.noarmor.gpg | sudo tee /usr/share/keyrings/tailscale-archive-keyring.gpg >/dev/null && \
  curl -fsSL https://pkgs.tailscale.com/stable/ubuntu/${CODENAME}.tailscale-keyring.list | sudo tee /etc/apt/sources.list.d/tailscale.list && \
  sudo nala update && \
  sudo nala install tailscale

# Install telegram
RUN aria2c -o telegram.tar.xz https://telegram.org/dl/desktop/linux && \
  tar -C $DESKTOP_ENVIRONMENT_SOURCE_HOME -xJf telegram.tar.xz && \
  rm telegram.tar.xz && \
  sudo ln -s $DESKTOP_ENVIRONMENT_SOURCE_HOME/Telegram/Telegram /usr/local/bin/telegram

# Install thorium
RUN URL=$(curl -fsSL https://api.github.com/repos/gz83/thorium/releases?per_page=20 | jq -r '[.[] | .assets[] | select(.name | endswith("_AVX2.deb"))] | first | .browser_download_url') && \
  aria2c -o thorium.deb $URL && \
  sudo nala install ./thorium.deb && \
  rm thorium.deb

# Install timeago
RUN sudo aria2c -d /usr/local/bin -o timeago https://raw.githubusercontent.com/sabrehagen/timeago/master/timeago && \
  sudo chmod +x /usr/local/bin/timeago

# Install tmpmail
RUN sudo aria2c -d /usr/local/bin -o tmpmail https://raw.githubusercontent.com/sdushantha/tmpmail/master/tmpmail && \
  sudo chmod +x /usr/local/bin/tmpmail

# Install tmux
RUN sudo nala update && \
  sudo nala install libevent-dev libncurses-dev bison && \
  git clone --depth 100 https://github.com/sabrehagen/tmux $DESKTOP_ENVIRONMENT_SOURCE_TMUX && \
  cd $DESKTOP_ENVIRONMENT_SOURCE_TMUX && \
  sh autogen.sh && \
  ./configure --prefix=/usr --sysconfdir=/etc --enable-sixel && \
  make -j$(nproc) && \
  sudo make install && \
  make clean

# Install tormix
RUN sudo aria2c -d /usr/local/bin -o tormix https://raw.githubusercontent.com/ckardaris/tormix/master/tormix && \
  sudo chmod +x /usr/local/bin/tormix

# Install tracexec
RUN curl -fsSL https://github.com/kxxt/tracexec/releases/latest/download/tracexec-x86_64-unknown-linux-gnu.tar.gz | \
  sudo tar -C /usr/local/bin -xzf - tracexec

# Install vcsh
RUN sudo nala update && \
  sudo nala install automake ronn && \
  git clone --depth 100 https://github.com/sabrehagen/vcsh $DESKTOP_ENVIRONMENT_SOURCE_VCSH && \
  cd $DESKTOP_ENVIRONMENT_SOURCE_VCSH && \
  ./bootstrap.sh && \
  ./configure \
  --prefix=/usr \
  --sysconfdir=/etc \
  --disable-tests \
  --with-man-page=yes \
  --with-zsh-completion-dir=/usr/share/zsh/vendor-completions && \
  make -j$(nproc) && \
  sudo make install && \
  make clean

# Install vikunja
RUN LATEST=$(curl --fail --head --location --output /dev/null --show-error --silent --write-out '%{url_effective}' https://github.com/go-vikunja/vikunja/releases/latest | xargs basename) && \
  aria2c --out vikunja.zip https://github.com/go-vikunja/vikunja/releases/download/$LATEST/vikunja-$LATEST-linux-amd64-full.zip && \
  unzip vikunja.zip vikunja-$LATEST-linux-amd64 && \
  sudo install --mode 755 vikunja-$LATEST-linux-amd64 /usr/local/bin/vikunja && \
  rm -rf vikunja.zip vikunja-$LATEST-linux-amd64

# Install walogram
RUN git clone --depth 100 https://github.com/sabrehagen/walogram $DESKTOP_ENVIRONMENT_SOURCE_WALOGRAM && \
  cd $DESKTOP_ENVIRONMENT_SOURCE_WALOGRAM && \
  sudo make install

# Install warnai
RUN sudo nala update && \
  sudo nala install xfconf && \
  git clone --depth 100 https://github.com/sabrehagen/warnai $DESKTOP_ENVIRONMENT_SOURCE_WARNAI && \
  sudo ln -s $DESKTOP_ENVIRONMENT_SOURCE_WARNAI/warnai /usr/local/bin

# Install whatfiles
RUN git clone --depth 100 https://github.com/spieglt/whatfiles $DESKTOP_ENVIRONMENT_SOURCE_WHATFILES && \
  cd $DESKTOP_ENVIRONMENT_SOURCE_WHATFILES && \
  make -j$(nproc) && \
  sudo make install

# Install whatrust
RUN aria2c --out whatrust.deb https://github.com/sabrehagen/whatRust/releases/download/deb-latest/whatRust_amd64.deb && \
  sudo nala install ./whatrust.deb && \
  rm whatrust.deb

# Install xava
RUN LATEST=$(curl -fsSL https://api.github.com/repos/nikp123/xava/releases | jq -r '[.[] | select(any(.assets[]; .name == "xava-x86_64.AppImage"))][0].tag_name') && \
  aria2c -o xava.appimage https://github.com/nikp123/xava/releases/download/${LATEST}/xava-x86_64.AppImage && \
  chmod +x xava.appimage && \
  ./xava.appimage --appimage-extract && \
  rm xava.appimage && \
  mv squashfs-root $DESKTOP_ENVIRONMENT_SOURCE_HOME/xava && \
  sudo ln -sf $DESKTOP_ENVIRONMENT_SOURCE_HOME/xava/usr/bin/xava /usr/local/bin/xava && \
  sudo ln -sf $DESKTOP_ENVIRONMENT_SOURCE_HOME/xava/usr/share/xava /usr/share/xava && \
  sudo ln -sf $DESKTOP_ENVIRONMENT_SOURCE_HOME/xava/usr/lib/xava /usr/lib/xava

# Install xcolor
RUN cargo install xcolor

# Install xwinwrap
RUN sudo nala update && \
  sudo nala install libx11-dev libxext-dev libxrender-dev x11proto-xext-dev xorg-dev && \
  git clone --depth 100 https://github.com/sabrehagen/xwinwrap.git $DESKTOP_ENVIRONMENT_SOURCE_XWINWRAP && \
  cd $DESKTOP_ENVIRONMENT_SOURCE_XWINWRAP && \
  make -j$(nproc) && \
  sudo make install

# Install yarn
RUN curl -fsSL https://dl.yarnpkg.com/debian/pubkey.gpg | sudo gpg --dearmor --output /etc/apt/keyrings/yarn.gpg && \
  echo 'deb [signed-by=/etc/apt/keyrings/yarn.gpg] https://dl.yarnpkg.com/debian stable main' | sudo tee /etc/apt/sources.list.d/yarn.list && \
  sudo nala update && \
  sudo nala install --no-install-recommends yarn

# Install npm global utilities
RUN npm install --global \
  @earendil-works/pi-coding-agent \
  @openai/codex \
  @sourcegraph/amp \
  aicommit2 \
  carbonyl \
  clipboard-cli \
  diff-so-fancy \
  github-email \
  gsd-pi \
  http-server \
  imgur-uploader-cli \
  nodemon \
  rebase-editor \
  vercel

# Install zvm and zig
RUN curl -fsSL https://raw.githubusercontent.com/tristanisham/zvm/master/install.sh | bash -s - -- --no-env && \
  LATEST=$(curl -fsSL https://ziglang.org/download/index.json | jq -r '[keys_unsorted[] | select(. != "master")] | first') && \
  yes | $HOME/.zvm/self/zvm use ${LATEST}

# Install vs code wal theme
RUN git clone --depth 100 https://github.com/sabrehagen/vscode-wal $DESKTOP_ENVIRONMENT_SOURCE_VSCODE_WAL && \
  yarn --cwd $DESKTOP_ENVIRONMENT_SOURCE_VSCODE_WAL

# Configure openvpn
RUN mkdir -p $HOME/.config/openvpn && \
  sudo mknod -m u=rw,go= $HOME/.config/openvpn/tun c 10 200 && \
  sudo chown $USER:$USER $HOME/.config/openvpn/tun

# Configure x11 permissions and touchpad tap to click
RUN sudo sed -i 's/allowed_users=console/allowed_users=anybody/' /etc/X11/Xwrapper.config && \
  echo needs_root_rights=yes | sudo tee --append /etc/X11/Xwrapper.config >/dev/null && \
  sudo chmod u+s /usr/bin/xinit && \
  sudo mkdir -p /etc/X11/xorg.conf.d && \
  echo 'Section "InputClass"\n Identifier "touchpad"\n MatchIsTouchpad "on"\n Driver "libinput"\n Option "Tapping" "on"\n Option "libinput Accel Speed" "0.5"\n Option "Natural Scrolling" "true"\nEndSection' | sudo tee /etc/X11/xorg.conf.d/90-touchpad.conf >/dev/null

# Configure nvidia as on-demand offload gpu, enable fan control, and allow headless operation
RUN echo 'Section "OutputClass"\n Identifier "nvidia"\n MatchDriver "nvidia-drm"\n Driver "nvidia"\n Option "AllowEmptyInitialConfiguration" "true"\n Option "Coolbits" "4"\n Option "PrimaryGPU" "no"\nEndSection' | sudo tee /etc/X11/xorg.conf.d/20-nvidia.conf >/dev/null

# Restore file ownership and file mode required for chrome-sandbox binaries
RUN sudo find $DESKTOP_ENVIRONMENT_SOURCE_HOME -type f -name chrome-sandbox \
  -exec chown root:root {} \; \
  -exec chmod u=srwx,go=rx {} \;

# Make bwrap setuid-root so glycin loaders (used by GTK) can create sandboxes inside the container
RUN sudo chown root:root /usr/bin/bwrap 2>/dev/null || true && \
  sudo chmod u+s /usr/bin/bwrap 2>/dev/null || true

# Clone the desktop environment
RUN git clone https://github.com/$DESKTOP_ENVIRONMENT_GITHUB_USER/desktop-environment $DESKTOP_ENVIRONMENT_SOURCE_DESKTOP_ENVIRONMENT || \
  git clone https://github.com/sabrehagen/desktop-environment $DESKTOP_ENVIRONMENT_SOURCE_DESKTOP_ENVIRONMENT

# If the CACHEBUST_DOTFILES build arg is supplied, rebuild from static dotfiles onwards
ARG CACHEBUST_DOTFILES
RUN echo 'Building from dotfiles...'

# Clone user dotfiles or fallback to sabrehagen dotfiles
RUN vcsh clone https://github.com/sabrehagen/dotfiles

# Bootstrap dotfiles
RUN $HOME/.dotfiles-bootstrap.sh

# Use tini to manage child processes
ENTRYPOINT ["tini", "--"]

# Run startup script and keep the container running
CMD ["zsh", "-c", "$HOME/.config/scripts/startup.sh & sleep infinity"]

# Record container build information
ARG DESKTOP_ENVIRONMENT_CONTAINER_BUILD_DATE
ENV DESKTOP_ENVIRONMENT_CONTAINER_BUILD_DATE=$DESKTOP_ENVIRONMENT_CONTAINER_BUILD_DATE
ARG DESKTOP_ENVIRONMENT_CONTAINER_GIT_SHA
ENV DESKTOP_ENVIRONMENT_CONTAINER_GIT_SHA=$DESKTOP_ENVIRONMENT_CONTAINER_GIT_SHA
ARG DESKTOP_ENVIRONMENT_CONTAINER_IMAGE_NAME
ENV DESKTOP_ENVIRONMENT_CONTAINER_IMAGE_NAME=$DESKTOP_ENVIRONMENT_CONTAINER_IMAGE_NAME
