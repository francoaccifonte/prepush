function prepush_rspec() {
  # Get the list of modified .rb files compared to master
  default_main_name="main"
  main_branch=$(git rev-parse --abbrev-ref origin/HEAD 2>/dev/null | sed 's|^origin/||')
  main_branch=${main_branch:-$default_main_name}
  merge_base=$(git merge-base "$main_branch" HEAD)
  modified_files=$(git diff --name-status "$merge_base" -- '*_spec.rb' | awk '$1 != "D" {print $2}')
  
  if [[ -n "$modified_files" ]]; then
    modified_files="spec/services/flag_evaluation/enforce_dsl_for_new_flags_definitions_spec.rb"$'\n'"$modified_files"
  fi

  if [[ -z "$modified_files" ]]; then
    echo "No modified Ruby files detected."
    return 0
  fi

  # Run rspec on each modified file
  echo "Running rspec on the following files:"
  echo "$modified_files"
  echo "$modified_files" | xargs bundle exec rspec
}
