from peewee import *
from datetime import date
 
db = PostgresqlDatabase('rk3', user='postgres', password='1234', host='localhost', port=5432)
 
class Satellite(Model):
id = AutoField()
name = CharField()
start_date = DateField()
country = CharField()
 
class Meta:
database = db
table_name = 'satellite'
 
class Flight(Model):
id = AutoField()
satellite_id = ForeignKeyField(Satellite, backref='flights')
launch_time = TimeField()
launch_date = DateField()
week_day = CharField()
type = IntegerField(constraints=[Check('type IN (0, 1)')])
 
class Meta:
    database = db
    table_name = 'flight'
 
db.connect()
db.create_tables([Satellite, Flight])
 
# Запрос №1
today = date.today()
 
query = (Satellite
.select(Satellite.country)
.join(Flight)
.where((today - Satellite.start_date).days / 365 > 80)
.where((Flight.launch_date <= today) & (Flight.type == 1))
.where(~Flight.id.in_(
    Flight
    .select()
    .where(Flight.type == 0)
    .where(Flight.launch_date >= Satellite.start_date)
))
.group_by(Satellite.country)
.having(fn.COUNT(Satellite.id) == Satellite.select().count()))
 
for result in query:
    print(result.country)
 
# Запрос №2
 
today = date.today()
 
september_start = date(today.year, 9, 1)
december_end = date(today.year, 12, 31)
 
query = (Satellite
.select(Satellite.name)
.join(Flight, on=(Satellite.id == Flight.satellite_id))
.where(Flight.launch_date < september_start)
.where(Flight.type == 1)
.where(Satellite.id.in_(
    Flight
    .select(Flight.satellite_id)
    .where(Flight.launch_date > december_end)
    .where(Flight.type == 0)
))
.where(Satellite.id.not_in(
    Flight
    .select(Flight.satellite_id)
    .where((Flight.launch_date >= september_start) & (Flight.launch_date <= december_end))
))
.group_by(Satellite.name))
 
for result in query:
    print(result.name)
 
# Запрос №3
current_year = date.today().year
last_year = current_year - 1
 
start_of_last_year = date(last_year, 1, 1)
end_of_last_year = date(last_year, 12, 31)
 
query = (Satellite
.select(Satellite.name, fn.MAX(Flight.launch_date).alias('last_arrival'))
.join(Flight, on=(Satellite.id == Flight.satellite_id))
.where(Flight.type == 0)
.where(Flight.launch_date >= start_of_last_year)
.where(Flight.launch_date <= end_of_last_year)
.group_by(Satellite.name)
.order_by(fn.MAX(Flight.launch_date).desc())
.limit(1)
)
 
for result in query:
    print(f"Спутник: {result.name}, Дата последнего возвращения: {result.last_arrival}")