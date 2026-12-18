# Pharmacy Management System

A simple app for a pharmacy central store that supplies medicine to multiple shops. It tracks where stock comes from, where it goes, how much is in hand, and what new stock just arrived.

## Features

- Login with roles — Admin, Manager and Staff. Admin does everything; Manager handles inventory, transfers and invoices; Staff can only view products and stock.
- Products with stock quantity and low-stock alerts
- Stock movements — in from suppliers, out to shops, transfers. Stock-in records the serial/batch number, expiry date and pack size.
- Store-to-shop transfers with invoices — no open selling. Each invoice has a discount in rupees and a payment status (Paid / Pending), with Mark Paid and a narrow thermal receipt for small printers.
- Invoices for store-to-shop deliveries
- Reports by day, month and year — per shop, how much stock went out, how much was paid and how much is pending
- Dashboard with totals and today's movements

## Getting Started

1. Create a free project at supabase.com and copy its URL and anon key.
2. Put them in `lib/config/supabase_config.dart`.
3. Create the tables `profiles`, `shops`, `products`, `stock_movements`, `invoices` and `invoice_items` in Supabase.
4. Run `flutter pub get` and `flutter run`.

Built with Flutter + Supabase.
