create database miniproject;
use miniproject;

drop database miniproject;
create table users (
    user_id int primary key auto_increment,
    username varchar(50) unique not null,
    password varchar(255) not null,
    email varchar(100) unique not null,
    created_at datetime default current_timestamp
);

create table posts (
    post_id int primary key auto_increment,
    user_id int,
    content text not null,
    created_at datetime default current_timestamp,
    foreign key (user_id) references users(user_id) on delete cascade
);

create table comments (
    comment_id int primary key auto_increment,
    post_id int,
    user_id int,
    content text not null,
    created_at datetime default current_timestamp,
    foreign key (post_id) references posts(post_id) on delete cascade,
    foreign key (user_id) references users(user_id) on delete cascade
);

create table friends (
    user_id int,
    friend_id int,
    status varchar(20) check (status in ('pending', 'accepted')),
    primary key (user_id, friend_id),
    foreign key (user_id) references users(user_id) on delete cascade,
    foreign key (friend_id) references users(user_id) on delete cascade,
    check (user_id != friend_id)
);

create table likes (
    user_id int,
    post_id int,
    primary key (user_id, post_id),
    foreign key (user_id) references users(user_id) on delete cascade,
    foreign key (post_id) references posts(post_id) on delete cascade
);

INSERT INTO users(username,password, email) 
VALUES 
('Vu Anh Duc','123','vuanhduc@gmail.com'),
('Nguyen Hai Duong','123','haiduong@gmail.com'),
('Minh Hieu','123','minhhieu@gmail.com');

-- Posts
INSERT INTO posts(user_id, content) VALUES
(1, 'Hello world'),
(2, 'My first post'),
(3, 'Good morning');

-- Likes
INSERT INTO likes(user_id, post_id) VALUES
(2,1),
(3,1),
(1,2);

-- Comments
INSERT INTO comments(user_id, post_id, content) VALUES
(2,1,'Nice'),
(3,1,'Great'),
(1,2,'Cool');

-- Friends
INSERT INTO friends(user_id, friend_id, status) VALUES
(1,2,'accepted'),
(1,3,'accepted'),
(2,3,'pending');

-- REQ-01: Hiển thị hồ sơ người dùng an toàn
create view vw_UserInfo as
select  user_id, username, email, created_at
from Users;
select * from vw_UserInfo;

--  REQ-02: Báo cáo tương tác bài viết
-- lấy bảng post là gốc dùng left join  
create view  vw_PostStatistics
as 
select
	p.post_id, 
    p.content as post_content, 
    u.username as author_name,
    count( l.user_id) as total_likes,
    count( c.comment_id) as total_comments
from posts p
join users u on p.user_id = u.user_id
left join likes l on p.post_id = l.post_id
left join comments c on p.post_id = c.post_id
group by p.post_id, u.username;		

select * from vw_PostStatistics;

--  REQ-03: Đăng ký người dùng mới 
delimiter $$ 
create procedure check_user (
	in p_username varchar(50),
    in p_password varchar(255),
    in p_email varchar(100) 
)
begin 
	if p_email in (	select email from users) then 
		set @message ='email đã được sử dụng';
	else
		insert into users( username , password , email)
        value (p_username, p_password, p_email);
	end if;
end $$
delimiter ;

call check_user('abc', '123', 'minhhieu@gmail.com');
select  @message ;

-- REQ-04: Đăng bài viết mới 
-- dùng last_insert_id là lấy con số đang nằm trong cái máy photocopy (last_insert_id), đem dán vào cái cổng đầu ra (n_post_id)"
delimiter $$
create procedure new_article (
	in n_user_id int ,
    in n_content text,
    out n_post_id int 
)
begin 
	insert into posts(user_id, content)
    values (n_user_id, n_content);
    
    -- dùng id vừa tăng gắn vào đầu ra
    set n_post_id = last_insert_id();
end $$
delimiter ;

call new_article(1, 'nội dung bài viết mới', @new_id);
select @new_id;


-- REQ-05: Lấy danh sách bạn bè phân trang 
delimiter // 
create procedure list_frined (
	in m_user_id  int ,
    in m_limit int ,
    in m_offset int 
) 
begin 
	select 	u.username , 
			u.email 
    from Friends f
    join users u on f.friend_id = u.user_id 
    where f.status = 'accepted' and f.user_id  = m_user_id
    limit m_limit
    offset m_offset;

end //
delimiter ;
call list_frined(1, 10, 0);
select * from friends;

-- REQ-06: Tối ưu hóa Newsfeed
create index idx_post_user_created on Posts(user_id, created_at);


--  REQ-07: Xóa dữ liệu phân tầng (Cascade Delete)
show create table posts;

alter table posts drop foreign key posts_ibfk_1;

alter table posts 
add constraint fk_posts_users
foreign key (user_id) references users(user_id) 
on delete cascade;
