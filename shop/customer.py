from functools import wraps

from django.contrib import messages
from django.contrib.staticfiles import finders
from django.db import transaction
from django.shortcuts import get_object_or_404, redirect, render
from django.views.decorators.http import require_POST

from .models import StockItem, User
from .services import place_order, price_kopecks, priced_products


STAFF_ROLES = ("Менеджер", "Администратор")


def login(request):
    if request.session.get("user_id"):
        return redirect("main")
    if request.method == "POST":
        username = request.POST.get("username", "").strip()
        user = User.objects.select_related("role").filter(login=username).first()
        if user:
            request.session.flush()
            request.session["user_id"] = user.pk
            request.session["staff"] = user.role.name in STAFF_ROLES
            request.session["full_name"] = f"{user.last_name} {user.first_name} {user.middle_name}"
            return redirect("main")
        messages.error(request, "Логин не найден. Проверьте написание и повторите вход.")
    return render(request, "login.html")


@require_POST
def logout(request):
    request.session.flush()
    return redirect("main")


def signed_in(view):
    @wraps(view)
    def check(request, *args, **kwargs):
        user_id = request.session.get("user_id")
        request.customer = User.objects.select_related("role").filter(pk=user_id).first()
        if not request.customer:
            request.session.flush()
            return redirect("login")
        return view(request, *args, **kwargs)
    return check


def quantity_from(request):
    value = request.POST.get("quantity", "")
    if not value.isdecimal() or len(value) > 9 or int(value) < 1:
        raise ValueError("Введите целое количество от 1 до доступного остатка.")
    return int(value)


@signed_in
def product(request, pk):
    products = priced_products().select_related("manufacturer", "subcategory__category")
    item = get_object_or_404(products, pk=pk)
    cart = request.session.get("cart", {})
    stock = list(item.stock_items.select_related("variant").order_by("id"))
    for row in stock:
        row.remaining = max(0, row.available - cart.get(str(row.id), 0))

    if request.method == "POST":
        selected = request.POST.get("stock")
        row = next((s for s in stock if str(s.id) == selected), None)
        try:
            quantity = quantity_from(request)
            if not row or quantity > row.remaining:
                raise ValueError("Выберите доступное исполнение и проверьте количество с учётом корзины.")
            cart[selected] = cart.get(selected, 0) + quantity
            request.session["cart"] = cart
            return redirect("cart")
        except ValueError as error:
            messages.error(request, str(error))

    picture = f"Images/{item.image}"
    return render(request, "product_detail.html", {
        "product": item,
        "picture": picture if item.image and finders.find(picture) else "picture.png",
        "stock": stock,
        "in_stock": any(row.remaining for row in stock),
        "price": price_kopecks(item),
    })


@signed_in
def cart(request):
    quantities = request.session.get("cart", {})
    items = StockItem.objects.filter(pk__in=quantities).select_related("product", "variant").order_by("id")
    products = priced_products().filter(stock_items__pk__in=quantities)
    prices = {p.id: price_kopecks(p) for p in products}
    total = 0
    for item in items:
        item.quantity = quantities[str(item.pk)]
        item.price = prices[item.product_id]
        item.amount = item.price * item.quantity
        total += item.amount
    clients = None
    if request.customer.role.name in STAFF_ROLES:
        clients = User.objects.filter(role__name="Авторизованный пользователь").order_by("last_name", "first_name")
    return render(request, "cart.html", {"items": items, "total": total, "clients": clients})


@require_POST
@signed_in
def update_cart(request, pk):
    quantities = request.session.get("cart", {})
    key = str(pk)
    if key not in quantities:
        messages.error(request, "Этой позиции уже нет в корзине. Проверьте список товаров.")
    elif request.POST.get("action") == "remove":
        del quantities[key]
    else:
        try:
            quantity = quantity_from(request)
            if not StockItem.objects.filter(pk=pk, available__gte=quantity).exists():
                raise ValueError("На складе меньше товара. Уменьшите количество или удалите позицию.")
            quantities[key] = quantity
        except ValueError as error:
            messages.error(request, str(error))
    request.session["cart"] = quantities
    return redirect("cart")


@require_POST
@signed_in
def cancel(request):
    request.session.pop("cart", None)
    return redirect("main")


@require_POST
@signed_in
@transaction.atomic
def confirm(request):
    quantities = request.session.get("cart", {})
    if not quantities or request.session.load().get("cart") != quantities:
        messages.error(request, "Корзина уже изменилась. Проверьте её содержимое.")
        return redirect("cart")
    client_id = request.customer.pk
    if request.customer.role.name in STAFF_ROLES:
        selected = request.POST.get("client", "")
        if not selected.isdecimal() or len(selected) > 9 or not User.objects.filter(
            pk=selected, role__name="Авторизованный пользователь"
        ).exists():
            messages.error(request, "Выберите покупателя из списка клиентов.")
            return redirect("cart")
        client_id = int(selected)
    try:
        number = place_order(client_id, quantities)
    except ValueError as error:
        messages.error(request, f"{error} Проверьте количество в корзине.")
        return redirect("cart")
    del request.session["cart"]
    request.session.save()
    messages.success(request, f"Заказ № {number} оформлен.")
    if request.customer.role.name in STAFF_ROLES:
        return redirect("orders")
    return redirect("main")
