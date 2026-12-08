from decimal import Decimal

from django.conf import settings
from django.db.models import Sum
from django.shortcuts import render

from .services import price_kopecks, priced_products


def main_view(request):
    products = (
        priced_products()
        .select_related("subcategory__category", "manufacturer")
        .annotate(available=Sum("stock_items__available", default=0))
        .order_by("article")
    )
    for product in products:
        product.base_price = Decimal(product.base_price_kopecks) / 100
        product.price = Decimal(price_kopecks(product)) / 100
        product.picture = "picture.png"
        if product.image and (settings.BASE_DIR / "static" / "Images" / product.image).is_file():
            product.picture = f"Images/{product.image}"
    return render(request, "main.html", {"products": products})
