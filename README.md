# Affinity Answers — Technical Assignment

Full Stack Engineering solutions for Python web scraping, SQL database querying, and Unix shell scripting.

## Repository Structure

```
├── README.md
├── question1/
│   ├── scraper.py          # Python web scraper for MDComputers
│   └── requirements.txt    # Python dependencies
├── question2/
│   └── queries.sql         # SQL queries for the Rfam database
└── question3/
    └── companies.sh        # Shell script for S&P 500 CSV processing
```

---

## Question 1 — Python Web Scraper

### Description

A Python program that extracts product information (name and selling price) from [MDComputers.in](https://mdcomputers.in/) for a user-supplied search term.

### Prerequisites

- Python 3.7 or higher
- `pip` (Python package manager)

### Setup

```bash
cd question1
pip install -r requirements.txt
```

### Usage

```bash
python scraper.py
```

The program will prompt for a search term:

```
Enter search term: external hard drive
```

### Example Output

```
Search results for: "external hard drive"
Total products found: 20

No.   Product Name                                                 Selling Price    Original Price
-------------------------------------------------------------------------------------------------
1     EK-Loop Connect - External USB Cable (1M)                    ₹550             ₹1,299
2     Pioneer 240GB Type-C External SSD                            ₹4,999           ₹9,900
3     Seagate Expansion 1TB External Hard Drive                    ₹9,140           ₹10,000
...
-------------------------------------------------------------------------------------------------
```

### How It Works

1. Accepts a search term from the user via `input()`.
2. URL-encodes the term and constructs the MDComputers search URL.
3. Sends an HTTP GET request using `requests`.
4. Parses the HTML response with `BeautifulSoup`.
5. Extracts product names (`.product-entities-title`) and prices (selling price from `span.ins span.amount`, original price from `span.del span.amount`).
6. Displays results in a formatted table.

### Error Handling

- Empty search term
- Network connection failures
- HTTP errors (e.g., 403, 500)
- Request timeouts
- No products found for the search term

### Assumptions

- The MDComputers website structure (CSS class names) remains consistent.
- Products without a discounted price display their regular price as the selling price.

---

## Question 2 — SQL Queries (Rfam Database)

### Description

Three SQL queries against the public [Rfam MySQL database](https://docs.rfam.org/en/latest/database.html).

### Database Connection

```
Host:     mysql-rfam-public.ebi.ac.uk
Port:     4497
User:     rfamro
Password: (none)
Database: Rfam
```

```bash
mysql --user rfamro --host mysql-rfam-public.ebi.ac.uk --port 4497 --database Rfam
```

### Running the Queries

You can run all queries from the command line:

```bash
mysql --user rfamro --host mysql-rfam-public.ebi.ac.uk --port 4497 --database Rfam < question2/queries.sql
```

Or paste individual queries into a MySQL client.

### Query A — Acacia Plant Count

Counts how many types of Acacia plants are present in the `taxonomy` table.

**Approach:** Filters the `species` column for names starting with `"Acacia "` using `LIKE`.

### Query B — Longest Wheat DNA Sequence

Finds which type of wheat has the longest DNA sequence.

**Approach:** Joins `rfamseq` (which has `length`) with `taxonomy` (which has `species`) on `ncbi_id`, filters for Triticum (wheat genus), and returns the top result by length.

### Query C — Family Listing with Pagination

Lists family accession, family name, and maximum DNA sequence length for families where the max length exceeds 1,000,000 — returns the 9th page (15 results per page).

**Approach:** Joins `family`, `full_region`, and `rfamseq`; groups by family; filters with `HAVING`; sorts by max length descending; and uses `LIMIT 15 OFFSET 120` for page 9.

### Assumptions

- "Types of Acacia" refers to distinct species entries starting with "Acacia" in the taxonomy table.
- "Type of wheat" refers to Triticum species (the scientific genus for wheat).
- DNA sequence length is the `length` column in the `rfamseq` table.

---

## Question 3 — Unix Shell Script

### Description

A shell script that downloads and processes a CSV dataset of S&P 500 companies, extracting company name, headquarters location, and founding year, sorted by founding year.

### Prerequisites

- Bash shell
- Standard Unix utilities: `curl`, `awk`, `sort`, `printf`

### Usage

```bash
chmod +x question3/companies.sh
./question3/companies.sh "https://raw.githubusercontent.com/datasets/s-and-p-500-companies/refs/heads/main/data/constituents.csv"
```

### Example Output

```
S&P 500 Companies — Sorted by Founding Year
=============================================

No.   Company Name                             Location                            Founded
----  ---------------------------------------- ----------------------------------- -------
1     Bank of New York Mellon                   New York City, New York             1784
2     Citigroup                                 New York City, New York             1812
3     Colgate-Palmolive                         New York City, New York             1806
...
```

### How It Works

1. Accepts the CSV URL as a command-line argument (`$1`).
2. Downloads the CSV data using `curl`.
3. Uses `awk` with a custom CSV parser to handle quoted fields containing commas (e.g., `"Saint Paul, Minnesota"`).
4. Extracts company name (column 2), headquarters location (column 5), and founding year (column 8).
5. Sorts records numerically by founding year.
6. Displays results in a formatted table with row numbers.

### Error Handling

- Missing URL argument
- Failed download (network error or invalid URL)

### Assumptions

- The CSV follows the expected 8-column format with headers.
- The founding year is in the 8th column; some entries with extra annotations (e.g., `"2013 (1888)"`) are used as-is for sorting by the leading year.

---

## Dependencies

| Question | Dependencies |
|----------|-------------|
| Q1 | Python 3.7+, `requests`, `beautifulsoup4` |
| Q2 | MySQL client (or any MySQL-compatible client) |
| Q3 | Bash, `curl`, `awk`, `sort` |
