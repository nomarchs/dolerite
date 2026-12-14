# Image builds and the hardware setup they defer to the machine's first boot.
# Sourced by dolerite-apply-hardware and dolerite-provision-hardware; no shebang.
#
# An image is built away from the machine it will run on, so hardware setup
# during the build would describe the builder, not the target. The builder
# declares the build in a root-owned manifest before it runs
# dolerite-apply-system in the image root:
#
#   /var/lib/dolerite/image/target
#     format=1
#     platform=x86
#
# While it exists, dolerite-apply-hardware queues each hardware leaf in
# /var/lib/dolerite/image/deferred-steps instead of running it, and arms
# dolerite-provision-hardware.service. On the machine's first boot that service,
# or the platform's own first boot, retires the manifest (to target.booted) and
# runs the queue on the real hardware. Unknown manifest keys are ignored so the
# format can grow.
#
# Root always uses the fixed paths. Only a non-root test may move them under
# DOLERITE_IMAGE_ROOT, so no environment variable can make a live system defer,
# skip or replay its hardware setup.

dolerite_image_init() {
  if (( EUID == 0 )); then
    dolerite_image_root=""
  elif [[ -n ${DOLERITE_IMAGE_ROOT:-} ]]; then
    dolerite_image_root=$DOLERITE_IMAGE_ROOT
  else
    echo "Error: image setup state is root-owned; run as root" >&2
    return 1
  fi

  dolerite_image_dir=$dolerite_image_root/var/lib/dolerite/image
  dolerite_image_manifest=$dolerite_image_dir/target
  dolerite_image_queue=$dolerite_image_dir/deferred-steps
  dolerite_image_initramfs_baseline=$dolerite_image_dir/initramfs-inputs
  dolerite_image_boot_rebuild=$dolerite_image_dir/boot-rebuild
  dolerite_image_unit=dolerite-provision-hardware.service
  dolerite_image_systemd_dir=$dolerite_image_root/etc/systemd/system
}

# Owned by whoever runs this (root on a live system), not a symlink, and not
# writable by anyone else.
dolerite_image_trusted() {
  local path=$1 owner mode

  [[ -e $path && ! -L $path ]] || return 1
  read -r owner mode < <(stat -c '%u %a' -- "$path") || return 1
  (( owner == EUID && (8#$mode & 8#022) == 0 ))
}

dolerite_image_manifest_present() {
  [[ -e $dolerite_image_manifest || -L $dolerite_image_manifest ]]
}

# Sets dolerite_image_platform, or fails without guessing whether this is a build.
dolerite_image_read_manifest() {
  local line key value format="" platform=""

  if [[ ! -d $dolerite_image_dir || ! -f $dolerite_image_manifest ]] || ! dolerite_image_trusted "$dolerite_image_dir" ||
    ! dolerite_image_trusted "$dolerite_image_manifest"; then
    echo "Error: $dolerite_image_manifest is not a root-owned regular file" >&2
    return 1
  fi

  while IFS= read -r line || [[ -n $line ]]; do
    [[ -n $line && $line != \#* ]] || continue
    if [[ $line != *=* ]]; then
      echo "Error: $dolerite_image_manifest is malformed: $line" >&2
      return 1
    fi
    key=${line%%=*}
    value=${line#*=}
    case $key in
      format) format=$value ;;
      platform) platform=$value ;;
    esac
  done <"$dolerite_image_manifest"

  if [[ $format != "1" ]]; then
    echo "Error: $dolerite_image_manifest is not format=1" >&2
    return 1
  fi
  # Builders written before the platform names settled say generic.
  if [[ $platform == "generic" ]]; then
    platform=x86
  fi
  if [[ $platform != "x86" ]]; then
    echo "Error: $dolerite_image_manifest names no known platform: ${platform:-none}" >&2
    return 1
  fi

  dolerite_image_platform=$platform
}

# Holds the image state still for the rest of the caller, so hardware setup and
# a first-boot run never overlap or decide from a manifest the other retires.
# A machine that was never an image has no state and nothing to lock.
dolerite_image_lock() {
  [[ -e $dolerite_image_dir || -L $dolerite_image_dir ]] || return 0
  if [[ ! -d $dolerite_image_dir ]] || ! dolerite_image_trusted "$dolerite_image_dir"; then
    echo "Error: $dolerite_image_dir is not a root-owned directory" >&2
    return 1
  fi
  exec {dolerite_image_lock_fd}>>"$dolerite_image_dir/lock" || return 1
  flock "$dolerite_image_lock_fd"
}

dolerite_image_write_queue() {
  local tmp

  tmp=$(mktemp "$dolerite_image_dir/.deferred-steps.XXXXXX") || return 1
  if (( $# )); then
    printf '%s\n' "$@" >"$tmp" || { rm -f "$tmp"; return 1; }
  fi
  chmod 0644 "$tmp" && mv -f "$tmp" "$dolerite_image_queue"
}

# Queue every leaf install/hardware/all.sh would run, in its order, running
# none of them, then arm the first-boot service. Rerunning rewrites the same queue.
dolerite_image_defer_hardware() {
  local listing
  local -a steps=()

  listing=$(
    run_logged() {
      [[ $1 == "$DOLERITE_INSTALL"/hardware/*.sh && $1 != *..* ]] || {
        echo "Error: cannot defer a step outside the hardware setup: $1" >&2
        exit 1
      }
      printf 'install/%s\n' "${1#"$DOLERITE_INSTALL"/}"
    }
    source "$DOLERITE_INSTALL/hardware/all.sh"
  ) || return 1

  [[ -z $listing ]] || mapfile -t steps <<<"$listing"
  dolerite_image_write_queue "${steps[@]}" || return 1

  install -d -m 0755 "$dolerite_image_systemd_dir/multi-user.target.wants" &&
    install -m 0644 "$DOLERITE_INSTALL/provisioning/$dolerite_image_unit" "$dolerite_image_systemd_dir/$dolerite_image_unit" &&
    ln -sfn "/etc/systemd/system/$dolerite_image_unit" "$dolerite_image_systemd_dir/multi-user.target.wants/$dolerite_image_unit" ||
    return 1

  echo "Image build for $dolerite_image_platform: deferred ${#steps[@]} hardware steps to first boot"
}
