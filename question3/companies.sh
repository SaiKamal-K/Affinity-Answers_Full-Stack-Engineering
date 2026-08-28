#!/bin/bash
# =============================================================================
# companies.sh — S&P 500 Company Information Extractor
# =============================================================================
# Accepts a URL to a CSV dataset of S&P 500 companies as a command-line
# argument, downloads the data, extracts company name, headquarters location,
# and founding year, sorts by founding year, and displays the results.
#
# Usage:
#   ./companies.sh "https://raw.githubusercontent.com/.../constituents.csv"
#
# Expected CSV columns:
#   Symbol, Security, GICS Sector, GICS Sub-Industry,
#   Headquarters Location, Date added, CIK, Founded
# =============================================================================

# ---- Error handling ----

# Check that a URL argument was provided
if [ -z "$1" ]; then
    echo "Error: No URL provided."
    echo "Usage: $0 <csv-url>"
    exit 1
fi

CSV_URL="$1"

# ---- Download the CSV data ----

# Use curl to fetch the CSV; fail silently on HTTP errors (-f)
# and follow redirects (-L).  Output is stored in a variable.
CSV_DATA=$(curl -sfL "$CSV_URL")

# Check if curl succeeded
if [ $? -ne 0 ] || [ -z "$CSV_DATA" ]; then
    echo "Error: Failed to retrieve data from the provided URL."
    echo "URL: $CSV_URL"
    exit 1
fi

# ---- Process and display the data ----

# Print a header line, then use awk to:
#   1. Skip the CSV header row (NR == 1)
#   2. Parse each line handling quoted fields that contain commas
#   3. Extract company name (field 2), location (field 5), founded year (field 8)
#   4. Sort the output by founding year (numeric sort on the third column)

echo ""
echo "S&P 500 Companies — Sorted by Founding Year"
echo "============================================="
printf "\n%-5s %-40s %-35s %-10s\n" "No." "Company Name" "Location" "Founded"
printf "%-5s %-40s %-35s %-10s\n" "----" "----------------------------------------" "-----------------------------------" "-------"

echo "$CSV_DATA" | awk -F',' '
# ---- CSV parser that handles quoted fields containing commas ----
# Standard comma-split fails when fields like "Saint Paul, Minnesota" appear.
# This function reassembles quoted fields that were incorrectly split.
{
    # Skip the header row
    if (NR == 1) next

    # Parse the line into proper fields, respecting double-quoted values
    n = 0           # field counter
    remainder = $0  # the full input line

    while (length(remainder) > 0) {
        n++
        if (substr(remainder, 1, 1) == "\"") {
            # Quoted field — find the closing quote
            remainder = substr(remainder, 2)  # strip leading quote
            closing = index(remainder, "\"")
            if (closing > 0) {
                fields[n] = substr(remainder, 1, closing - 1)
                # Skip past closing quote and the comma after it
                remainder = substr(remainder, closing + 1)
                if (substr(remainder, 1, 1) == ",") {
                    remainder = substr(remainder, 2)
                }
            } else {
                # No closing quote found — take the rest of the line
                fields[n] = remainder
                remainder = ""
            }
        } else {
            # Unquoted field — split at the next comma
            comma_pos = index(remainder, ",")
            if (comma_pos > 0) {
                fields[n] = substr(remainder, 1, comma_pos - 1)
                remainder = substr(remainder, comma_pos + 1)
            } else {
                fields[n] = remainder
                remainder = ""
            }
        }
    }

    # fields[2] = Security (company name)
    # fields[5] = Headquarters Location
    # fields[8] = Founded year
    company  = fields[2]
    location = fields[5]
    founded  = fields[8]

    # Clean up the founded year — some entries have extra info like "2013 (1888)"
    # Extract just the leading numeric year
    gsub(/^[ \t]+|[ \t]+$/, "", founded)

    # Print tab-separated for sorting
    if (length(company) > 0) {
        print founded "\t" company "\t" location
    }
}
' | sort -t$'\t' -k1,1n | awk -F'\t' '
{
    # Number the rows and format the output
    count++
    printf "%-5d %-40s %-35s %-10s\n", count, $2, $3, $1
}
'

echo ""
