function prepush_rubocop() {
  modified_files=$(get_modified_files "*.rb")

  if [[ -z "$modified_files" ]]; then
    echo "No modified Ruby files detected."
    return 0
  fi

  # Run rubocop on each modified file
  echo "Running rubocop on the following files:"
  echo "$modified_files"
  echo "$modified_files" | xargs bundle exec rubocop -A
}
