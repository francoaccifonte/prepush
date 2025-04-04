# Source all .sh files in the scripts folder
for script in ./scripts/*.sh; do
  if [ -f "$script" ]; then
    source "$script"
  fi
done