FROM archlinux:latest
RUN pacman -Syu --noconfirm --needed base-devel git
RUN echo -e "%wheel      ALL=(ALL:ALL) ALL\nDefaults:%wheel      !authenticate" > /etc/sudoers.d/10-wheel \
	&& useradd user --create-home --groups wheel
USER user
RUN cd /tmp/ \
	&& git clone --depth 1 https://aur.archlinux.org/paru.git \
	&& cd paru \
	&& makepkg --noconfirm -si \
	&& cd .. \
	&& rm -rf paru
RUN paru -S --noconfirm nvidia-580xx-dkms sudo

RUN paru -S --noconfirm android-sdk-cmdline-tools-latest android-emulator
RUN sudo chmod a+rwx /opt/android-sdk
ENV ANDROID_HOME=/opt/android-sdk \
	PATH="${PATH}:/opt/android-sdk/flutter/bin:/opt/android-sdk/cmdline-tools/latest/bin:/opt/android-sdk/platform-tools:/opt/android-sdk/emulator"
RUN yes | sdkmanager --licenses
RUN sdkmanager "build-tools;36.1.0" platform-tools "platforms;android-36" "cmake;4.1.2" "ndk;29.0.14206865" "system-images;android-36;google_apis_playstore_ps16k;x86_64"
RUN avdmanager --silent create avd --name default-emu --package "system-images;android-36;google_apis_playstore_ps16k;x86_64"
RUN cd /tmp \
	&& curl https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_3.27.1-stable.tar.xz -o flutter.tar.xz \
	&& tar xf flutter.tar.xz \
	&& rm flutter.tar.xz \
    && mv flutter /opt/android-sdk/flutter
RUN yes | flutter doctor --android-licenses
RUN sudo usermod user -a -G kvm && echo "sudo chmod a+rwx /dev/kvm" > ~/.bashrc
RUN paru -S --noconfirm jdk17-openjdk && flutter config --jdk-dir /lib/jvm/java-17-openjdk
