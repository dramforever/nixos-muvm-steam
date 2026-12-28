{
  bashInteractive,
  config,
  lib,
  muvm,
  path,
  writeShellApplication,
  writeShellScript,
}:

let
  pkgsx86_64 = import path {
    system = "x86_64-linux";
    inherit config;
  };

  inherit (pkgsx86_64) steam-run-free mesa;
  mesa32 = pkgsx86_64.pkgsi686Linux.mesa;

  initScript = writeShellScript "muvm-steam-init.sh" ''
    # Workaround for etc overlay
    /run/muvm-host/run/current-system/sw/bin/ln \
      -snf /run/muvm-host/run/current-system /run/current-system

    ln -snf ${mesa} /run/opengl-driver
    ln -snf ${mesa32} /run/opengl-driver-32
    ln -s ${lib.getExe steam-run-free} /run/steam-run-free
    echo 1 > /proc/sys/kernel/print-fatal-signals
    echo enable-shm=no > /run/pulse.conf
  '';

  runnerScript = writeShellScript "muvm-steam-run" ''
    steam="$HOME/.local/share/Steam/steam.sh"
    shell="$1"
    shift

    echo >&2

    if [[ -x "$steam" ]]; then
      echo "Existing steam installation detected at:" >&2
      echo "  $steam" >&2
      echo >&2
    fi

    if (( "$#" == 0 )) && [[ -x "$steam" ]]; then
      PULSE_CLIENTCONFIG=/run/pulse.conf exec dbus-run-session /run/steam-run-free "$steam"
    fi

    echo "Run steam with:" >&2
    echo "  PULSE_CLIENTCONFIG=/run/pulse.conf dbus-run-session /run/steam-run-free /path/to/steam" >&2
    echo >&2

    if (( "$#" == 0 )); then
      exec -- "$shell"
      # Fallback
      exec "${lib.getExe bashInteractive}"
    else
      exec -- "$@"
    fi
  '';
in

writeShellApplication {
  name = "muvm-steam";
  text = ''
    exec ${lib.getExe muvm} -x ${initScript} -- ${runnerScript} "''${SHELL:-${lib.getExe bashInteractive}}" "$@"
  '';
}
