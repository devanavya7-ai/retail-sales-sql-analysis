# Cleaning Log

## 1. Date format
- **Problem:** Shipping time, monthly sales and yearly growth queries returned `NULL`. SQLite date functions could not read `order_date` and `ship_date` stored as `DD/MM/YYYY`.
- **Fix:** Converted both columns in `orders` to `YYYY-MM-DD` using `substr()`.
- **Check:** Monthly sales returned 48 months (starting 2015-01), yearly sales returned 2015 to 2018, and shipping days showed values for all four ship modes.
