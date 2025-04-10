function prepush_rubocop() {
  # Get the list of modified .rb files compared to master
  default_main_name="main"
  main_branch=$(git rev-parse --abbrev-ref origin/HEAD 2>/dev/null | sed 's|^origin/||')
  main_branch=${main_branch:-$default_main_name}
  modified_files=$(git diff --name-status "$main_branch" -- '*.rb' | awk '$1 != "D" {print $2}')

  if [[ -z "$modified_files" ]]; then
    echo "No modified Ruby files detected."
    return 0
  fi

  # Run rubocop on each modified file
  echo "Running rubocop on the following files:"
  echo "$modified_files"
  echo "$modified_files" | xargs bundle exec rubocop -A
}
