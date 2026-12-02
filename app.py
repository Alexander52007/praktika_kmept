import sqlite3
import tkinter as tk
from tkinter import messagebox, ttk

from store import ROOT, get_catalog, open_database


ASSETS = ROOT / "assets"
GREEN = "#24684D"
PALE = "#E5F1EA"
LOW_STOCK = "#FFC5AD"
INK = "#1D3028"


def rubles(kopecks):
    whole, fraction = divmod(kopecks, 100)
    ruble_part = f"{whole:,}".replace(",", " ")
    return f"{ruble_part},{fraction:02d} ₽"


def label(parent, text, size, bold=False, color=INK, **options):
    font = ("Arial", size, "bold" if bold else "normal")
    return tk.Label(parent, text=text, font=font, fg=color, bg=parent["bg"],
                    anchor="w", padx=0, pady=0, **options)


def product_card(parent, product):
    available = product["available"]
    color = LOW_STOCK if available <= 3 else "white"
    card = tk.Frame(parent, bg=color, highlightthickness=1, highlightbackground="#D4DED7")
    card.pack(fill="x", pady=(0, 8))
    card.columnconfigure(1, weight=1)

    path = ASSETS / "products" / (product["image"] or "")
    if not path.is_file():
        path = ASSETS / "picture.png"
    photo = tk.PhotoImage(file=str(path)).subsample(5)
    picture = tk.Label(card, image=photo, bg=color, bd=0)
    picture.image = photo
    picture.grid(row=0, column=0, padx=12, pady=12)

    details = tk.Frame(card, bg=color)
    details.grid(row=0, column=1, sticky="ew", padx=(2, 12), pady=9)
    label(details, f"{product['manufacturer']} | {product['name']}", 13, True).pack(anchor="w")
    label(details, product["category"], 11).pack(anchor="w", pady=(3, 0))
    amount = "много" if available > 5 else "мало"
    label(details, f"Наличие: {amount} ({available} шт.)", 11).pack(anchor="w")
    label(details, product["material"], 10, wraplength=380, justify="left").pack(anchor="w")

    price = label(card, rubles(product["price_kopecks"]), 15, True, GREEN)
    price.grid(row=0, column=2, sticky="e", padx=(0, 16))


def show_catalog(window, products):
    window.title("Тропа | Каталог снаряжения")
    window.geometry("940x690")
    window.minsize(800, 430)
    window.configure(bg="white")
    window.iconbitmap(str(ASSETS / "app.ico"))

    header = tk.Frame(window, bg=PALE)
    header.pack(fill="x")
    logo = tk.PhotoImage(file=str(ASSETS / "logo.png")).subsample(5)
    brand = tk.Label(header, image=logo, bg=PALE, bd=0)
    brand.image = logo
    brand.pack(side="left", padx=22, pady=10)

    heading = tk.Frame(window, bg="white")
    heading.pack(fill="x", padx=22, pady=(15, 10))
    label(heading, "Каталог снаряжения", 20, True).pack(side="left")
    label(heading, f"Моделей: {len(products)}", 11).pack(side="right")

    body = tk.Frame(window, bg="white")
    body.pack(fill="both", expand=True, padx=(22, 8), pady=(0, 10))
    canvas = tk.Canvas(body, bg="white", bd=0, highlightthickness=0)
    scroll = ttk.Scrollbar(body, orient="vertical", command=canvas.yview)
    scroll.pack(side="right", fill="y")
    canvas.pack(side="left", fill="both", expand=True, padx=(0, 6))
    canvas.configure(yscrollcommand=scroll.set, yscrollincrement=24)
    cards = tk.Frame(canvas, bg="white")
    item = canvas.create_window(0, 0, window=cards, anchor="nw")
    canvas.bind("<Configure>", lambda event: canvas.itemconfigure(item, width=event.width))
    cards.bind("<Configure>", lambda event: canvas.configure(scrollregion=canvas.bbox("all")))
    window.bind("<MouseWheel>", lambda event: canvas.yview_scroll(-int(event.delta / 120) * 3, "units"))
    window.bind("<Prior>", lambda event: canvas.yview_scroll(-1, "pages"))
    window.bind("<Next>", lambda event: canvas.yview_scroll(1, "pages"))

    for product in products:
        product_card(cards, product)


def main():
    window = tk.Tk()
    window.withdraw()
    try:
        db = open_database()
        try:
            products = get_catalog(db)
        finally:
            db.close()
        show_catalog(window, products)
    except (sqlite3.Error, OSError, tk.TclError) as error:
        messagebox.showerror("Не удалось открыть каталог",
                             f"Проверьте папки database и assets и права на запись.\n\n{error}",
                             parent=window)
        window.destroy()
        return
    window.deiconify()
    window.mainloop()


if __name__ == "__main__":
    main()
