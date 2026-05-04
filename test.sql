create database test02;
use test02;

create table movies (
    movie_id varchar(5) primary key,
    title varchar(150) not null unique,
    genre varchar(50) not null,
    duration int not null,
    ticket_price decimal(10,2) not null,
    status varchar(20) not null check (status in ('Showing', 'Coming Soon', 'Ended'))
);

create table customers (
    customer_id varchar(5) primary key,
    full_name varchar(100) not null,
    email varchar(100) not null unique,
    phone varchar(15) not null,
    customer_type varchar(50) not null check (customer_type in ('Standard', 'VIP', 'Student'))
);

create table bookings (
    booking_id int auto_increment primary key,
    movie_id varchar(5) not null,
    customer_id varchar(5) not null,
    booking_date date not null,
    seat_number varchar(10),
    foreign key (movie_id) references movies(movie_id),
    foreign key (customer_id) references customers(customer_id)
);

create table payments (
    payment_id int auto_increment primary key,
    booking_id int not null,
    amount decimal(10,2) not null,
    payment_method varchar(50) not null,
    foreign key (booking_id) references bookings(booking_id)
);

--
alter table movies
add constraint duration check (duration > 0);

alter table movies
modify status varchar(20) default 'Coming Soon';

alter table movies
add release_year int;


insert into movies (movie_id, title, genre, duration, ticket_price, status, release_year)
values
	('V01', 'Lật Mặt 7', 'Gia đình', 138, 100000.00, 'Showing', 2024),
	('V02', 'Dune 2', 'Hành động', 166, 120000.00, 'Ended', 2024),
	('V03', 'Conan 27', 'Hoạt hình', 110, 90000.00, 'Showing', 2024),
	('V04', 'Mai', 'Tâm lý', 131, 100000.00, 'Ended', 2024),
	('V05', 'Joker 2', 'Tâm lý', 138, 150000.00, 'Showing', 2024);

insert into customers (customer_id, full_name, email, phone, customer_type)
values
	('C01', 'Phạm Minh Tuấn', 'tuan.pm@gmail.com', '0912223344', 'VIP'),
	('C02', 'Nguyễn Thu Thủy', 'thuy.nt@gmail.com', '0987778899', 'Standard'),
	('C03', 'Trần Trung Kiên', 'kien.tt@gmail.com', '0944556677', 'Student'),
	('C04', 'Hoàng Bảo Yến', 'yen.hb@gmail.com', '0966112233', 'Standard'),
	('C05', 'Ngô Quang Huy', 'huy.nq@gmail.com', '0977889900', 'VIP');

insert into bookings (booking_id, movie_id, customer_id, booking_date, seat_number)
values
	(1, 'V01', 'C01', '2025-11-10', 'A12'),
	(2, 'V03', 'C03', '2025-11-12', 'B05'),
	(3, 'V05', 'C05', '2025-11-15', 'F01'),
	(4, 'V01', 'C02', '2025-12-01', 'A13'),
	(5, 'V03', 'C01', '2025-12-05', 'C10'),
	(6, 'V05', 'C04', '2025-12-10', 'G08');

insert into payments (payment_id, booking_id, amount, payment_method)
values
	(1, 1, 100000.00, 'Ví điện tử'),
	(2, 2, 90000.00, 'Tiền mặt'),
	(3, 3, 150000.00, 'Thẻ');

--
SET SQL_SAFE_UPDATES = 0;

update customers
set customer_type = 'VIP'
where customer_id = 'C02';

update movies
set ticket_price = ticket_price * 0.95
where genre = 'Tâm lý';

delete from payments
where amount < 100000;

update movies
set status = 'Ended'
where release_year < 2024;

update bookings
set seat_number = 'S00'
where customer_id = 'C01'
	and booking_date between '2025-11-01' and '2025-11-30'
	and seat_number is null;

-- Cơ bản --
-- 1
select movie_id, title, genre, duration, ticket_price, status, release_year
from movies
where ticket_price between 80000 and 120000;

-- 2
select full_name, email
from customers
where full_name like 'Nguyễn%';

-- 3
select title, genre
from movies
order by duration desc;

-- 4
select movie_id, title, genre, duration, ticket_price, status, release_year
from movies
order by release_year desc
limit 3;

-- 5
select booking_id, movie_id, customer_id, booking_date, seat_number
from bookings
where booking_date between '2025-11-01' and '2025-11-30';

-- 6 
select movie_id, title, genre, duration, ticket_price, status, release_year
from movies
where title like 'L%'
	or title like '%i';
    
-- 7 
select booking_id, movie_id, customer_id, booking_date, seat_number
from bookings
where booking_date between '2025-11-01' and '2025-12-15';

-- 8
select customer_id, full_name, email, phone, customer_type
from customers
order by full_name asc;
  
-- Nâng cao --
-- 1 
select c.full_name, c.customer_type, b.booking_id, b.movie_id, b.customer_id, b.booking_date, b.seat_number
from bookings b
join customers c on c.customer_id = b.customer_id 
where c.customer_type = 'VIP';

-- 2
select m.genre, count(m.genre)
from movies m
group by m.genre;

-- 3
select c.customer_id, c.full_name, count(b.booking_id) 
from customers c
left join bookings b on c.customer_id = b.customer_id
group by c.customer_id, c.full_name;

-- 4
select movie_id, title, genre, duration, ticket_price, status, release_year
from movies
where movie_id not in (
    select movie_id
    from bookings
);

-- 5
select c.customer_id, c.full_name, sum(p.amount)
from customers c
join bookings b on c.customer_id = b.customer_id
join payments p on b.booking_id = p.booking_id
group by c.customer_id, c.full_name;

-- 6
select c.full_name
from customers c
join bookings b on c.customer_id = b.customer_id
group by c.customer_id, c.full_name
having count(distinct b.movie_id) > 2;

-- 7 
select distinct c.customer_id, c.full_name, c.email, c.phone, c.customer_type, m.ticket_price
from customers c
join bookings b on c.customer_id = b.customer_id
join movies m on b.movie_id = m.movie_id
where m.ticket_price = (
    select max(ticket_price)
    from movies
);

-- 8
select distinct m.movie_id, m.title, m.genre, m.duration, m.ticket_price, m.status, m.release_year
from movies m
join bookings b on m.movie_id = b.movie_id
where m.genre = 'Hành động';