from django.urls import path

from . import customer, orders


urlpatterns = [
    path("login/", customer.login, name="login"),
    path("logout/", customer.logout, name="logout"),
    path("product/<int:pk>/", customer.product, name="product"),
    path("cart/", customer.cart, name="cart"),
    path("cart/update/<int:pk>/", customer.update_cart, name="update-cart"),
    path("cart/cancel/", customer.cancel, name="cancel"),
    path("cart/confirm/", customer.confirm, name="confirm"),
    path("orders/", orders.orders, name="orders"),
    path("orders/<int:pk>/", orders.detail, name="order"),
    path("orders/<int:pk>/date/", orders.change_date, name="date"),
    path("orders/<int:pk>/delete/", orders.delete, name="delete-order"),
    path("orders/<int:pk>/remove/<int:stock_id>/", orders.delete, name="delete-item"),
]
