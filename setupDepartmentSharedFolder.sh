#!/bin/bash

# This script sets up shared department folders under a specified root folder,
# creates department groups if needed, assigns correct permissions,
# and ensures helpdesk has read-only access to all folders.

# Departments list (as an array)
DEPARTMENTS=("Sales" "HumanResources" "TechnicalOperations" "Helpdesk" "Research")

# Check if root folder was provided as argument
ROOT_FOLDER=$1
if [ -z "$ROOT_FOLDER" ]; then
    echo "Usage: $0 <root_folder_path>"
    exit 1
fi

# Check if script is run as root
if [ "$(whoami)" != "root" ]; then
    echo "This script must be run as root."
    exit 2
fi

# Check if root folder exists, if not create it
if [ ! -d "$ROOT_FOLDER" ]; then
    echo "Root folder does not exist. Creating $ROOT_FOLDER..."
    mkdir -p "$ROOT_FOLDER"
else
    echo "Root folder $ROOT_FOLDER exists."
fi

echo "Setting up folders under $ROOT_FOLDER..."

# Loop through departments
for DEPT in "${DEPARTMENTS[@]}"; do
    GROUP_NAME="$DEPT"

    # Check if the group exists, if not create it
    if ! getent group "$GROUP_NAME" > /dev/null; then
        echo "Group '$GROUP_NAME' does not exist. Creating group..."
        groupadd "$GROUP_NAME"
    else
        echo "Group '$GROUP_NAME' already exists."
    fi

    # Create department directory if it doesn't exist
    DEPT_DIR="$ROOT_FOLDER/$DEPT"
    if [ ! -d "$DEPT_DIR" ]; then
        echo "Creating department directory: $DEPT_DIR"
        mkdir "$DEPT_DIR"
    else
        echo "Department directory $DEPT_DIR already exists."
    fi

    # Set ownership and permissions
    echo "Setting permissions for $DEPT_DIR..."
    chown root:"$GROUP_NAME" "$DEPT_DIR"
    chmod 770 "$DEPT_DIR"

    # Grant Helpdesk group read-only access where needed
    if [ "$DEPT" != "Helpdesk" ]; then
        echo "Granting Helpdesk group read access to $DEPT_DIR"
        setfacl -m g:Helpdesk:rx "$DEPT_DIR"
    fi

    echo "Setup complete for $DEPT"
    echo "---------------------------"
done

echo "All department directories have been created and configured."

exit 0
