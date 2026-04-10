source /Users/francoaccifonte/hcp/prepush/config.sh

function prepush_packwerk() {
  modified_files=$(get_modified_files "*.rb")

  if [[ -z "$modified_files" ]]; then
    echo "No modified Ruby files detected. Skipping packwerk check."
    return 0
  fi

  if [[ ! -x "$PACKWERK_CHECK_SCRIPT" ]]; then
    echo "Packwerk check script not found or not executable: $PACKWERK_CHECK_SCRIPT"
    return 1
  fi

  echo "Running packwerk boundary check..."
  "$PACKWERK_CHECK_SCRIPT"
}
