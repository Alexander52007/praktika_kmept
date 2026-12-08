from datetime import date
from functools import wraps

from django.contrib import messages
from django.db import transaction
from django.db.models import F
from django.shortcuts import get_object_or_404, redirect, render
from django.views.decorators.http import require_POST

from .customer import STAFF_ROLES, signed_in
from .models import Order, StockItem


def staff_only(view):
    @wraps(view)
    @signed_in
    def check(request, *args, **kwargs):
        role = request.customer.role.name
        if role not in STAFF_ROLES:
            messages.error(request, "Управление заказами доступно только сотрудникам магазина.")
            return redirect("main")
        request.is_admin = role == "Администратор"
        return view(request, *args, **kwargs)
    return check


@staff_only
def orders(request):
    rows = Order.objects.select_related("user").order_by("-order_date", "-id")
    return render(request, "orders.html", {"orders": rows})


@staff_only
def detail(request, pk):
    order = get_object_or_404(Order.objects.select_related("user"), pk=pk)
    items = order.items.select_related("stock_item__product__manufacturer", "stock_item__variant")
    total = 0
    for item in items:
        item.amount = item.quantity * item.unit_price_kopecks
        total += item.amount
    return render(request, "order.html", {"order": order, "items": items, "total": total})


@require_POST
@staff_only
def change_date(request, pk):
    if not request.is_admin:
        messages.error(request, "Только администратор может изменить дату заказа.")
        return redirect("order", pk=pk)
    try:
        new_date = date.fromisoformat(request.POST.get("date", ""))
    except ValueError:
        messages.error(request, "Укажите существующую дату в календаре.")
        return redirect("order", pk=pk)
    if Order.objects.filter(pk=pk).update(order_date=new_date.isoformat()):
        messages.success(request, "Дата заказа изменена.")
    else:
        messages.error(request, "Заказ уже удалён. Проверьте список заказов.")
    return redirect("orders")


@require_POST
@staff_only
@transaction.atomic
def delete(request, pk, stock_id=None):
    if stock_id is not None and not request.is_admin:
        messages.error(request, "Только администратор может удалить позицию из заказа.")
        return redirect("order", pk=pk)
    order = Order.objects.filter(pk=pk).first()
    if not order:
        messages.error(request, "Заказ уже удалён. Проверьте список заказов.")
        return redirect("orders")

    items = order.items.all()
    if stock_id is not None:
        items = items.filter(stock_item_id=stock_id)
        if not items.exists():
            messages.error(request, "Позиция уже удалена. Проверьте состав заказа.")
            return redirect("order", pk=pk)
    for item in items:
        StockItem.objects.filter(pk=item.stock_item_id).update(available=F("available") + item.quantity)
    items.delete()
    if order.items.exists():
        messages.success(request, "Позиция удалена. Товар возвращён на склад.")
        return redirect("order", pk=pk)
    order.delete()
    messages.success(request, f"Заказ № {pk} удалён. Товары возвращены на склад.")
    return redirect("orders")
