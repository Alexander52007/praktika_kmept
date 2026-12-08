from datetime import date
from decimal import Decimal

from django import template
from django.template.defaultfilters import floatformat

from shop.models import Category


register = template.Library()


@register.simple_tag
def categories():
    return Category.objects.order_by("name")


@register.filter
def rubles(kopecks):
    return floatformat(Decimal(kopecks) / 100, "2g") + " ₽"


@register.filter
def order_date(value):
    return date.fromisoformat(value).strftime("%d.%m.%Y")
