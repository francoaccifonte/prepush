function prepush_eslint() {
  modified_files=$(get_modified_files "*.js" "*.ts" "*.tsx" "*.jsx")

  if [[ -z "$modified_files" ]]; then
    echo "No modified Javascript files detected."
    return 0
  fi

  echo "Running prettier on the following files:"
  echo "$modified_files"
  echo "$modified_files" | xargs yarn prettier --write

  echo "Running eslint --fix on the following files:"
  echo "$modified_files"
  echo "$modified_files" | xargs yarn eslint --fix
}
