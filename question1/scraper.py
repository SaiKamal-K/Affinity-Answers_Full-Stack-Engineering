"""
MDComputers Product Search Scraper
-----------------------------------
Extracts product information (name and selling price) from MDComputers.in
for a user-supplied search term.

Usage:
    python scraper.py

Dependencies:
    requests, beautifulsoup4 (install via: pip install -r requirements.txt)
"""

import sys
import urllib.parse

import requests
from bs4 import BeautifulSoup


# Base URL for MDComputers product search (OpenCart route)
BASE_SEARCH_URL = "https://mdcomputers.in/?route=product/search&search={query}"

# Mimic a standard browser to avoid being blocked by the server
REQUEST_HEADERS = {
    "User-Agent": (
        "Mozilla/5.0 (Windows NT 10.0; Win64; x64) "
        "AppleWebKit/537.36 (KHTML, like Gecko) "
        "Chrome/120.0.0.0 Safari/537.36"
    )
}

# HTTP request timeout in seconds
REQUEST_TIMEOUT = 15


def build_search_url(search_term):
    """Construct the MDComputers search URL for the given term.

    The search term is URL-encoded so that spaces and special characters
    are handled correctly in the query string.
    """
    encoded_term = urllib.parse.quote(search_term)
    return BASE_SEARCH_URL.format(query=encoded_term)


def fetch_page(url):
    """Send a GET request and return the Response object.

    Raises an exception if the request fails or returns a non-200 status.
    """
    response = requests.get(url, headers=REQUEST_HEADERS, timeout=REQUEST_TIMEOUT)
    response.raise_for_status()
    return response


def extract_selling_price(price_element):
    """Extract the selling price from a product's price container.

    MDComputers uses two nested spans inside span.price:
      - span.del > span.amount  → original (strikethrough) price
      - span.ins > span.amount  → current selling price

    If a discounted price exists (span.ins), that is returned.
    Otherwise, the full price text from the container is returned.
    """
    # Look for the discounted / selling price first
    ins_tag = price_element.select_one("span.ins span.amount")
    if ins_tag:
        return ins_tag.get_text(strip=True)

    # Fallback: no discount — return the full price text
    amount_tag = price_element.select_one("span.amount")
    if amount_tag:
        return amount_tag.get_text(strip=True)

    return price_element.get_text(strip=True)


def extract_original_price(price_element):
    """Extract the original (before-discount) price, if available.

    Returns None when the product has no discount.
    """
    del_tag = price_element.select_one("span.del span.amount")
    if del_tag:
        return del_tag.get_text(strip=True)
    return None


def parse_products(html_content):
    """Parse the HTML and return a list of product dictionaries.

    Each dictionary contains:
        - name:           product name (str)
        - selling_price:  current selling price (str)
        - original_price: original price before discount, or None
        - url:            product page URL (str or None)
    """
    soup = BeautifulSoup(html_content, "html.parser")
    product_cards = soup.select(".product-grid-item")

    products = []
    for card in product_cards:
        # --- Product name ---
        name_tag = card.select_one(".product-entities-title")
        name = name_tag.get_text(strip=True) if name_tag else "N/A"

        # --- Product URL ---
        link_tag = card.select_one(".product-image-link")
        url = link_tag["href"] if link_tag and link_tag.has_attr("href") else None

        # --- Prices ---
        price_tag = card.select_one("span.price")
        if price_tag:
            selling_price = extract_selling_price(price_tag)
            original_price = extract_original_price(price_tag)
        else:
            selling_price = "N/A"
            original_price = None

        products.append({
            "name": name,
            "selling_price": selling_price,
            "original_price": original_price,
            "url": url,
        })

    return products


def display_products(products, search_term):
    """Print extracted products in a readable tabular format."""
    print(f"\nSearch results for: \"{search_term}\"")
    print(f"Total products found: {len(products)}\n")

    # Column headers
    print(f"{'No.':<5} {'Product Name':<60} {'Selling Price':<16} {'Original Price':<16}")
    print("-" * 97)

    for index, product in enumerate(products, start=1):
        original = product["original_price"] if product["original_price"] else "-"
        print(
            f"{index:<5} "
            f"{product['name'][:58]:<60} "
            f"{product['selling_price']:<16} "
            f"{original:<16}"
        )

    print("-" * 97)


def main():
    """Main entry point — prompt for a search term and display results."""
    # Ensure stdout can handle the rupee symbol (₹) on Windows
    if sys.platform == "win32":
        sys.stdout.reconfigure(encoding="utf-8")

    search_term = input("Enter search term: ").strip()

    if not search_term:
        print("Error: Search term cannot be empty.")
        sys.exit(1)

    url = build_search_url(search_term)
    print(f"Searching MDComputers for: \"{search_term}\"")
    print(f"URL: {url}")

    # Fetch the search results page
    try:
        response = fetch_page(url)
    except requests.exceptions.ConnectionError:
        print("Error: Could not connect to mdcomputers.in. Check your internet connection.")
        sys.exit(1)
    except requests.exceptions.Timeout:
        print("Error: Request timed out. The server may be slow — try again later.")
        sys.exit(1)
    except requests.exceptions.HTTPError as e:
        print(f"Error: HTTP {e.response.status_code} — the server returned an error.")
        sys.exit(1)
    except requests.exceptions.RequestException as e:
        print(f"Error: An unexpected request error occurred: {e}")
        sys.exit(1)

    # Parse and display products
    products = parse_products(response.text)

    if not products:
        print(f"\nNo products found for \"{search_term}\".")
        sys.exit(0)

    display_products(products, search_term)


if __name__ == "__main__":
    main()
