from django.urls import path

from . import customer


urlpatterns = [
    path("login/", customer.login, name="login"),
    path("logout/", customer.logout, name="logout"),
    path("product/<int:pk>/", customer.product, name="product"),
    path("cart/", customer.cart, name="cart"),
    path("cart/update/<int:pk>/", customer.update_cart, name="update-cart"),
    path("cart/cancel/", customer.cancel, name="cancel"),
    path("cart/confirm/", customer.confirm, name="confirm"),
]
