create database	Ex01;
use Ex01;

create table accounts (
    account_id int auto_increment primary key,
    account_name varchar(50) not null,
    balance decimal(10,2) not null
);

insert into accounts (account_name, balance) values
('Nguyễn Văn A', 100.00),
('Nguyễn Văn B', 500.00);

delimiter $$

create procedure transfer_money(
    in from_account int,
    in to_account int,
    in amount decimal(10,2)
)
begin
    declare from_balance decimal(10,2);
    declare exit handler for sqlexception
    begin
        rollback;
    end;

    start transaction;

    select balance
    into from_balance
    from accounts
    where account_id = from_account
    for update;

    if from_balance >= amount then

        update accounts
        set balance = balance - amount
        where account_id = from_account;
        
        update accounts
        set balance = balance + amount
        where account_id = to_account;
        
        commit;

    else
        rollback;
    end if;

end$$

delimiter ;

call transfer_money(1, 2, 200.00);

select * from accounts;

