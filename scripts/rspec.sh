function prepush_rspec() {
  modified_files=$(get_modified_files "*_spec.rb")
  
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
