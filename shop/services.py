from datetime import date, timedelta

from django.db import transaction
from django.db.models import Exists, OuterRef

from .models import Order, OrderItem, Product, StockItem


ORDER_DATE = date(2027, 6, 1)


def priced_products():
    month_start = ORDER_DATE.replace(day=1)
    previous_month = (month_start - timedelta(days=1)).replace(day=1)
    sales = OrderItem.objects.filter(
        stock_item__product_id=OuterRef("pk"),
        order__order_date__gte=previous_month,
        order__order_date__lt=month_start,
    )
    return Product.objects.annotate(sold_last_month=Exists(sales))


def price_kopecks(product):
    if product.sold_last_month:
        return product.base_price_kopecks
    return (product.base_price_kopecks * 75 + 50) // 100


@transaction.atomic
def place_order(user_id, quantities):
    if not quantities:
        raise ValueError("В заказе нет товаров.")
    order = Order.objects.create(user_id=user_id, order_date=ORDER_DATE)
    for stock_id, quantity in quantities.items():
        if type(quantity) is not int or quantity < 1:
            raise ValueError("Количество должно быть положительным целым числом.")
        stock = StockItem.objects.filter(pk=stock_id).first()
        if stock is None or quantity > stock.available:
            raise ValueError("Выбранного количества нет на складе.")
        product = priced_products().get(pk=stock.product_id)

        order.items.create(
            stock_item=stock,
            quantity=quantity,
            unit_price_kopecks=price_kopecks(product),
        )
        stock.available -= quantity
        stock.save(update_fields=["available"])
    return order.pk
