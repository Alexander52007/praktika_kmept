# This is an auto-generated Django model module.
# You'll have to do the following manually to clean this up:
#   * Rearrange models' order
#   * Make sure each model has one field with primary_key=True
#   * Make sure each ForeignKey and OneToOneField has `on_delete` set to the desired behavior
#   * Remove `managed = False` lines if you wish to allow Django to create, modify, and delete the table
# Feel free to rename the models, but don't rename db_table values or field names.
from django.db import models

class Role(models.Model):
    name = models.TextField(unique=True)
    class Meta:
        managed = False
        db_table = 'roles'

class User(models.Model):
    login = models.TextField(unique=True)
    last_name = models.TextField()
    first_name = models.TextField()
    middle_name = models.TextField()
    role = models.ForeignKey(Role, models.DO_NOTHING, db_column='role_id')
    class Meta:
        managed = False
        db_table = 'users'

class Category(models.Model):
    name = models.TextField(unique=True)
    class Meta:
        managed = False
        db_table = 'categories'

class Subcategory(models.Model):
    category = models.ForeignKey(Category, models.DO_NOTHING, db_column='category_id')
    name = models.TextField()
    class Meta:
        managed = False
        db_table = 'subcategories'

class Manufacturer(models.Model):
    name = models.TextField(unique=True)
    class Meta:
        managed = False
        db_table = 'manufacturers'

class Product(models.Model):
    article = models.TextField(unique=True)
    name = models.TextField()
    subcategory = models.ForeignKey(Subcategory, models.DO_NOTHING, db_column='subcategory_id')
    manufacturer = models.ForeignKey(Manufacturer, models.DO_NOTHING, db_column='manufacturer_id')
    material = models.TextField()
    description = models.TextField()
    image = models.TextField(blank=True, null=True)
    base_price_kopecks = models.IntegerField()
    class Meta:
        managed = False
        db_table = 'products'

class Variant(models.Model):
    name = models.TextField(unique=True)
    class Meta:
        managed = False
        db_table = 'variants'

class StockItem(models.Model):
    product = models.ForeignKey(Product, models.DO_NOTHING, db_column='product_id', related_name='stock_items')
    variant = models.ForeignKey(Variant, models.DO_NOTHING, db_column='variant_id')
    available = models.IntegerField()
    class Meta:
        managed = False
        db_table = 'stock_items'

class Order(models.Model):
    order_date = models.TextField()
    user = models.ForeignKey(User, models.DO_NOTHING, db_column='user_id')
    class Meta:
        managed = False
        db_table = 'orders'

class OrderItem(models.Model):
    pk = models.CompositePrimaryKey('order_id', 'stock_item_id')
    order = models.ForeignKey(Order, models.CASCADE, db_column='order_id', related_name='items')
    stock_item = models.ForeignKey(StockItem, models.DO_NOTHING, db_column='stock_item_id')
    quantity = models.IntegerField()
    unit_price_kopecks = models.IntegerField()
    class Meta:
        managed = False
        db_table = 'order_items'
