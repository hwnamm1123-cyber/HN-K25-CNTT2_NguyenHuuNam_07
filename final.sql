drop database HTK07;

create database HTK07;
use HTK07;

-- tạo bảng bệnh nhân với thông tin định danh và ngày sinh
create table patients (
    patient_id int primary key,
    full_name varchar(255) not null,
    phone_number varchar(15) unique,
    gender varchar(10) not null,
    date_of_birth date check (date_of_birth < curdate())
);

-- tạo bảng bác sĩ với chuyên khoa và điểm đánh giá mặc định
create table doctors (
    doctor_id int primary key,
    full_name varchar(255) not null,
    specialty varchar(100) not null,
    phone_number varchar(15) unique,
    rating decimal(3,1) default 5.0 check (rating between 0.0 and 5.0)
);

-- tạo bảng phiếu hẹn liên kết bệnh nhân và bác sĩ
create table appointments (
    appointment_id int primary key,
    patient_id int,
    doctor_id int,
    appointment_time datetime not null,
    fee decimal(15,2) check (fee > 0),
    status varchar(20) check (status in ('booked', 'completed', 'cancelled')),
    foreign key (patient_id) references patients(patient_id),
    foreign key (doctor_id) references doctors(doctor_id)
);

-- tạo bảng hồ sơ khám bệnh để lưu chẩn đoán và đơn thuốc
create table medical_records (
    record_id int primary key,
    appointment_id int,
    symptoms text not null,
    diagnosis text not null,
    prescription text,
    record_date datetime default current_timestamp,
    foreign key (appointment_id) references appointments(appointment_id)
);

-- tạo bảng nhật ký để theo dõi diễn biến thăm khám
create table visit_log (
    log_id int primary key auto_increment,
    record_id int,
    doctor_id int,
    log_time datetime not null,
    note text,
    foreign key (record_id) references medical_records(record_id),
    foreign key (doctor_id) references doctors(doctor_id)
);

-- câu 1 chèn dữ liệu mẫu đúng theo bảng yêu cầu
insert into patients values 
(1, 'nguyen thi lan', '901234567', 'female', '1999-03-12'),
(2, 'tran van minh', '902345678', 'male', '1996-11-25'),
(3, 'le hoai phuong', '913456789', 'female', '2001-07-08'),
(4, 'pham duc anh', '984567890', 'male', '1998-01-19'),
(5, 'hoang ngoc mai', '975678901', 'female', '2000-09-30');

insert into doctors values 
(1, 'bs. nguyen van hai', 'noi', '931112223', 4.8),
(2, 'bs. tran thu ha', 'nhi', '932223334', 5.0),
(3, 'bs. le quoc tuan', 'ngoai', '933334445', 4.6),
(4, 'bs. pham minh chau', 'da lieu', '934445556', 4.9),
(5, 'bs. hoang gia bao', 'tim mach', '935556667', 4.7);

insert into appointments values 
(7001, 1, 1, '2024-05-20 08:00:00', 200000, 'booked'),
(7002, 2, 2, '2024-05-20 09:30:00', 250000, 'completed'),
(7003, 3, 3, '2024-05-20 10:15:00', 300000, 'booked'),
(7004, 4, 5, '2024-05-21 07:00:00', 350000, 'completed'),
(7005, 5, 4, '2024-05-21 08:45:00', 220000, 'cancelled');

insert into medical_records values 
(8001, 7002, 'sốt cao, ho', 'viêm họng', 'paracetamol + siro ho', '2024-05-20 10:00:00'),
(8002, 7004, 'đau ngực nhẹ', 'theo dõi tim mạch', 'vitamin + tái khám', '2024-05-21 08:00:00'),
(8003, 7001, 'đau bụng', 'rối loạn tiêu hóa', 'men tiêu hóa', '2024-05-20 09:00:00'),
(8004, 7003, 'đau vai gáy', 'căng cơ', 'giảm đau + nghỉ ngơi', '2024-05-20 11:00:00'),
(8005, 7005, 'ngứa da', 'dị ứng', 'thuốc bôi ngoài da', '2024-05-21 09:00:00');

insert into visit_log (log_id, record_id, doctor_id, log_time, note) values 
(1, 8003, 1, '2024-05-20 09:05:00', 'đã khám lần đầu'),
(2, 8001, 2, '2024-05-20 10:05:00', 'hoàn tất khám'),
(3, 8004, 3, '2024-05-20 11:10:00', 'tư vấn vật lý trị liệu'),
(4, 8002, 5, '2024-05-21 08:10:00', 'hướng dẫn tái khám'),
(5, 8005, 4, '2024-05-21 09:05:00', 'bệnh nhân hủy hẹn');

-- câu 2 cập nhật phí khám 10 phần trăm cho bệnh nhân sinh trước năm 2k
update appointments a
join patients p on a.patient_id = p.patient_id
set a.fee = a.fee * 1.1
where a.status = 'completed' and year(p.date_of_birth) < 2000;

-- xóa nhật ký cũ trước ngày 20 tháng 5 năm 2024
delete from visit_log where log_time < '2024-05-20 00:00:00';

-- câu 1 liệt kê bác sĩ có rating tốt hoặc chuyên khoa nhi
select full_name, specialty, rating 
from doctors 
where rating > 4.7 or specialty = 'nhi';

-- câu 2 tìm bệnh nhân theo khoảng năm sinh và đầu số điện thoại
select full_name, phone_number 
from patients 
where (date_of_birth between '1998-01-01' and '2001-12-31') 
and phone_number like '90%'; -- lưu ý dữ liệu mẫu là 901... nên dùng like 90 thay vì 090

-- câu 3 phân trang kết quả phiếu hẹn sắp xếp theo phí giảm dần
select appointment_id, appointment_time, fee 
from appointments 
order by fee desc 
limit 2 offset 2;

-- câu 1 tổng hợp thông tin khám từ nhiều bảng liên quan
select p.full_name as patient_name, d.full_name as doctor_name, d.specialty, a.fee, a.appointment_time
from appointments a
join patients p on a.patient_id = p.patient_id
join doctors d on a.doctor_id = d.doctor_id;

-- câu 2 thống kê doanh thu bác sĩ có tổng phí trên 500k
select d.full_name, sum(a.fee) as total_fee
from doctors d
join appointments a on d.doctor_id = a.doctor_id
where a.status = 'completed'
group by d.doctor_id, d.full_name
having total_fee > 500000;

-- câu 3 tìm bác sĩ giỏi nhất dựa trên rating cao nhất
select doctor_id, full_name, rating 
from doctors 
where rating = (select max(rating) from doctors);

-- câu 1 tạo chỉ mục để tăng tốc độ lọc trạng thái và phí khám
create index idx_appointment_status_fee on appointments (status, fee);

-- câu 2 tạo khung nhìn báo cáo tổng quát cho các bác sĩ
create view vw_doctor_performance as
select 
    d.full_name, 
    count(a.appointment_id) as total_appointments, 
    sum(a.fee) as total_revenue
from doctors d
left join appointments a on d.doctor_id = a.doctor_id
where a.status != 'cancelled' or a.status is null
group by d.doctor_id, d.full_name;

-- câu 1 tự động ghi nhật ký khi bệnh nhân hoàn tất buổi khám
delimiter //
create trigger trg_after_appointment_complete
after update on appointments
for each row
begin
    declare v_record_id int;
    if new.status = 'completed' and old.status != 'completed' then
        select record_id into v_record_id from medical_records where appointment_id = new.appointment_id limit 1;
        insert into visit_log (record_id, doctor_id, log_time, note)
        values (v_detail_id, new.doctor_id, now(), 'visit completed');
    end if;
end //
delimiter ;

-- câu 2 cộng thêm 0.1 điểm rating cho bác sĩ sau mỗi ca khám thành công
delimiter //
create trigger trg_increase_doctor_rating
after insert on appointments
for each row
begin
    if new.status = 'completed' then
        update doctors 
        set rating = least(rating + 0.1, 5.0)
        where doctor_id = new.doctor_id;
    end if;
end //
delimiter ;

-- câu 1 đánh giá hiệu quả doanh thu của bác sĩ
delimiter //
create procedure sp_get_doctor_revenue_level(in p_doctor_id int, out p_message varchar(50))
begin
    declare v_total_fee decimal(15,2);
    select coalesce(sum(fee), 0) into v_total_fee 
    from appointments 
    where doctor_id = p_doctor_id and status = 'completed';
    
    if v_total_fee > 1000000 then set p_message = 'high revenue';
    elseif v_total_fee = 1000000 then set p_message = 'target met';
    else set p_message = 'normal';
    end if;
end //
delimiter ;

