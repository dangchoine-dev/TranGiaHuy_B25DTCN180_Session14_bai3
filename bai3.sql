create database bai3s14;
use bai3s14;
create table patients (
    patient_id int primary key,
    full_name varchar(100)
);
create table medicines (
    medicine_id int primary key,
    name varchar(100),
    price decimal(18,2),
    stock int
);
create table patient_invoices (
    patient_id int primary key,
    total_due decimal(18,2),
    last_updated datetime,
    foreign key (patient_id) references patients(patient_id)
);
insert into patients values
(1,'nguyen van an'),
(2,'tran ha linh');
insert into medicines values
(1,'amoxicillin 500mg',15000,100),
(2,'panadol extra',5000,5);
insert into patient_invoices values
(1,0,now()),
(2,0,now());
drop procedure if exists issue_medicine;
delimiter $$
create procedure issue_medicine(
    in p_patient_id int,
    in p_medicine_id int,
    in p_quantity int,
    out p_message varchar(255)
)
begin
    declare v_stock int;
    declare v_price decimal(18,2);
    declare v_total decimal(18,2);
    declare exit handler for sqlexception
    begin
        rollback;
    end;
    start transaction;
    select stock, price
    into v_stock, v_price
    from medicines
    where medicine_id = p_medicine_id
    for update;
    if v_stock < p_quantity then
        rollback;
        set p_message = 'loi: so luong ton kho khong du';
    else
        set v_total = v_price * p_quantity;
        update medicines
        set stock = stock - p_quantity
        where medicine_id = p_medicine_id;
        update patient_invoices
        set total_due = total_due + v_total,
            last_updated = now()
        where patient_id = p_patient_id;
        commit;
        set p_message = 'da cap phat thanh cong';
    end if;
end$$
delimiter ;
select * from medicines;
select * from patient_invoices;
call issue_medicine(1,2,2,@msg);
select @msg;
call issue_medicine(1,2,10,@msg);
select @msg;
select * from medicines;
select * from patient_invoices;