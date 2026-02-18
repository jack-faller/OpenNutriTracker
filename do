#!/bin/sh
set -ex
if [ "${1+x}" != x ]; then
	exit 0
fi
X="$1"
shift
case "$X" in
	docker-build)
		docker build docker -t opennutri
		;;
	docker-run)
		QT_X11_ARGS="--env=QT_X11_NO_MITSHM=1"
		if [ -n "$WAYLAND_DISPLAY" ]; then QT_X11_ARGS=""; fi
		docker run \
			   --runtime=nvidia \
			   --env NVIDIA_DRIVER_CAPABILITIES=all --env NVIDIA_VISIBLE_DEVICES=all \
			   --interactive --tty \
			   --env XDG_RUNTIME_DIR=/tmp \
			   --volume /tmp/.X11-unix:/tmp/.X11-unix \
			   --env WAYLAND_DISPLAY="$WAYLAND_DISPLAY" \
			   --volume "$XDG_RUNTIME_DIR/$WAYLAND_DISPLAY:/tmp/$WAYLAND_DISPLAY" \
			   --env DISPLAY="$DISPLAY" \
			   --env QT_QPA_PLATFORM="$QT_QPA_PLATFORM" \
			   --env QT_QPA_PLATFORM_THEME="$QT_QPA_PLATFORM_THEME" \
			   --user $(id -u):$(id -g) \
			   $QT_X11_ARGS \
			   --device /dev/kvm:rwm \
			   --volume "$(dirname $(realpath "$0")):/app" --workdir /app \
			   --name opennutri opennutri bash
		;;
	emu)
		emulator -gpu on -accel on -avd default-emu -netdelay none -netspeed full -memory 4096 -cores 4 2>&1 > /tmp/emu.log &
		;;
	deps)
		flutter pub get
		;;
	build)
		flutter pub run build_runner build
		;;
	run)
		flutter run /app/build/main.dart
		;;
esac
exec "$0" "$@"
