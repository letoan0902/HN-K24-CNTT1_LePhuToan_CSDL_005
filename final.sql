create database student_course_management;
use student_course_management;

-- Phần 1

-- bảng students
create table students (
student_id int primary key auto_increment,
full_name varchar(100) not null,
email varchar(100) unique not null,
phone varchar(20),
balance decimal(12, 2) default 0 check (balance >= 0)
);

-- bảng student_profiles
create table student_profiles (
profile_id int primary key auto_increment,
student_id int unique not null,
address varchar(200),
education_level enum('University', 'College', 'High School', 'Master', 'PhD'),
bio text,
foreign key (student_id) references students(student_id)
);

-- bảng courses
create table courses (
course_id int primary key auto_increment,
course_name varchar(200) not null,
description text,
price decimal(12, 2) check (price >= 0),
duration int check (duration > 0),
status enum('active', 'inactive') default 'active'
);

-- bảng enrollments
create table enrollments (
enrollment_id int primary key auto_increment,
student_id int not null,
course_id int not null,
enrollment_date datetime default current_timestamp,
status enum('active', 'pending', 'cancelled') default 'pending',
foreign key (student_id) references students(student_id),
foreign key (course_id) references courses(course_id),
unique (student_id, course_id)
);

-- bảng payments
create table payments (
payment_id int primary key auto_increment,
enrollment_id int not null,
amount decimal(12, 2) check (amount >= 0),
payment_date datetime default current_timestamp,
payment_method enum('Banking', 'Credit Card', 'Wallet', 'Voucher'),
foreign key (enrollment_id) references enrollments(enrollment_id)
);

-- thêm dữ liệu vào bảng students
insert into students (student_id, full_name, email, phone, balance) values
(1, 'Nguyen Van A', 'anv@gmail.com', '901111111', 5000000),
(2, 'Tran Thi B', 'btt@yahoo.com', '902222222', 0),
(3, 'Le Van C', 'cle@gmail.com', '903333333', 1200000),
(4, 'Pham Minh D', 'dpham@hotmail.com', '904444444', 200000),
(5, 'Hoang Anh E', 'ehoang@gmail.com', '905555555', 10000000);

-- thêm dữ liệu vào bảng student_profiles
insert into student_profiles (profile_id, student_id, address, education_level, bio) values
(101, 1, 'Ha Noi', 'University', 'Yeu thich lap trinh'),
(102, 2, 'Da Nang', 'High School', 'Muon hoc thiet ke'),
(103, 3, 'HCM', 'Master', 'Chuyen gia du lieu'),
(104, 4, 'Can Tho', 'College', 'Nguoi moi bat dau'),
(105, 5, 'Hai Phong', 'PhD', 'Nghien cuu sinh');

-- thêm dữ liệu vào bảng courses
insert into courses (course_id, course_name, price, duration, status) values
(1, 'Fullstack Java', 2000000, 40, 'active'),
(2, 'Python for Data Science', 1500000, 30, 'active'),
(3, 'ReactJS Advanced', 1200000, 20, 'inactive'),
(4, 'Graphic Design Basic', 800000, 15, 'active'),
(5, 'MySQL Database Master', 500000, 10, 'active');

-- thêm dữ liệu vào bảng enrollments
insert into enrollments (enrollment_id, student_id, course_id, enrollment_date, status) values
(1001, 1, 1, '2023-10-15', 'active'),
(1002, 2, 4, '2023-11-20', 'active'),
(1003, 1, 2, '2024-01-05', 'pending'),
(1004, 3, 5, '2023-12-12', 'cancelled'),
(1005, 4, 1, '2024-01-18', 'active');

-- thêm dữ liệu vào bảng payments
insert into payments (payment_id, enrollment_id, amount, payment_date, payment_method) values
(501, 1001, 2000000, '2023-10-15', 'Banking'),
(502, 1002, 800000, '2023-11-20', 'Credit Card'),
(503, 1005, 2000000, '2024-01-18', 'Wallet'),
(504, 1004, 500000, '2023-12-12', 'Banking'),
(505, 1001, 0, '2023-10-16', 'Voucher');

-- giảm giá 10% cho các khóa học 'inactive'
update courses 
set price = price * 0.9 
where status = 'inactive';

-- xóa các bản ghi đăng ký 'cancelled' và tạo trước 01/01/2024
-- trùng paymnent nên dính lỗi, vì vậy phải xóa trước
delete from payments 
where enrollment_id in (
select enrollment_id from enrollments 
where status = 'cancelled' and enrollment_date < '2024-01-01'
);

-- sau đó xóa enrollments
delete from enrollments 
where status = 'cancelled' and enrollment_date < '2024-01-01';

-- Phần 2

-- danh sách khóa học có giá > 1000000đ và thời lượng > 30h
select course_name, price, duration from courses 
where price > 1000000 and duration > 30
order by price desc;

-- thông tin học viên có email @gmail.com và số dư > 500000đ
select full_name, email, balance from students
where email like '%@gmail.com' and balance > 500000;

-- top 3 khóa học có giá cao nhất
select course_name, price from courses
order by price desc
limit 3 offset 1;

-- Phần 3

-- thông tin đăng ký khóa học với trạng thái 'active'
select s.full_name, c.course_name, e.enrollment_date, e.status from enrollments e
join students s on e.student_id = s.student_id
join courses c on e.course_id = c.course_id
where e.status = 'active'
order by e.enrollment_date desc;

-- tính tổng doanh thu theo phương thức thanh toán
select payment_method, sum(amount) total_revenue from payments 
group by payment_method
having sum(amount) > 2000000
order by sum(amount) desc;

-- tìm khóa học chưa có học viên đăng ký
select c.course_name, c.price from courses c
left join enrollments e on c.course_id = e.course_id
where e.enrollment_id is null;

-- Phần 4

-- tạo index trên cột email của bảng students
create index idx_student_email on students(email);

-- tạo view thống kê đăng ký và thanh toán của học viên
create or replace view vw_student_enrollments as
select s.student_id, s.full_name,
count(distinct case when e.status = 'active' then e.enrollment_id end) total_active_courses,
ifnull(sum(p.amount), 0) total_paid
from students s
left join enrollments e on s.student_id = e.student_id
left join payments p on e.enrollment_id = p.enrollment_id
group by s.student_id, s.full_name;

-- Phần 5

-- cập nhật trạng thái đăng ký khi có thanh toán
delimiter //
create trigger trg_after_payment_insert
after insert on payments
for each row
begin
update enrollments
set status = 'active'
where enrollment_id = new.enrollment_id;
end //
delimiter ;

-- ngăn chặn đăng ký trùng lặp
delimiter //
create trigger trg_prevent_duplicate_enrollment
before insert on enrollments
for each row
begin
declare v_count int;

select count(*) into v_count
from enrollments
where student_id = new.student_id
and course_id = new.course_id
and status in ('pending','active');

if v_count > 0 then
signal sqlstate '45000'
set message_text = 'Học viên đã đăng ký khóa học này rồi!';
end if;
end //
delimiter ;

-- Phần 6

-- procedure 1: tính tổng doanh thu của khóa học
delimiter //
create procedure sp_get_course_revenue(
in p_course_id int,
out p_total_revenue decimal(12, 2)
)
begin
declare v_exists int default 0;

select count(*) into v_exists
from courses
where course_id = p_course_id;

if v_exists = 0 then
set p_total_revenue = 0;
else
select ifnull(sum(p.amount), 0) into p_total_revenue
from payments p
join enrollments e on p.enrollment_id = e.enrollment_id
where e.course_id = p_course_id;
end if;
end //
delimiter ;

-- procedure 2: xử lý giao dịch mua khóa học
delimiter //
create procedure sp_buy_course(
in p_student_id int,
in p_course_id int,
in p_amount decimal(12, 2)
)
begin
declare v_balance decimal(12, 2);
declare v_enrollment_id int;
declare v_student_exists int default 0;
declare v_course_exists int default 0;

declare exit handler for sqlexception
begin
rollback;
resignal;
end;

start transaction;

select count(*) into v_student_exists
from students
where student_id = p_student_id;

select count(*) into v_course_exists
from courses
where course_id = p_course_id;

if v_student_exists = 0 or v_course_exists = 0 then
rollback;
signal sqlstate '45000'
set message_text = 'student or course not found';
end if;

select balance into v_balance
from students
where student_id = p_student_id
for update;

if v_balance < p_amount then
rollback;
signal sqlstate '45000'
set message_text = 'Không đủ số dư';
end if;

update students
set balance = balance - p_amount
where student_id = p_student_id;

insert into enrollments (student_id, course_id, status)
values (p_student_id, p_course_id, 'active');

set v_enrollment_id = last_insert_id();

insert into payments (enrollment_id, amount, payment_method)
values (v_enrollment_id, p_amount, 'Banking');

commit;

select 'Giao dịch thành công' message;
end //
delimiter ;