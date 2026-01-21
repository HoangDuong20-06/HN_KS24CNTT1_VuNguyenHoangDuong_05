SET SQL_SAFE_UPDATES = 0;
DROP DATABASE IF EXISTS coursedata;
CREATE DATABASE coursedata;
USE coursedata;
-- Bảng học viên
CREATE TABLE Students(
   student_id  INT PRIMARY KEY,
   full_name VARCHAR(200),
   email VARCHAR(200) UNIQUE,
   phonenumber VARCHAR(11),
   balance DECIMAL(10,2)
);
-- Bảng hồ sơ chi tiết
CREATE TABLE Student_Profiles(
   profile_id INT PRIMARY KEY,
   student_id INT UNIQUE,
   address VARCHAR(200),
   education_level VARCHAR(100),
   bio VARCHAR(20) UNIQUE,
   FOREIGN KEY (student_id) REFERENCES Students(student_id)
);
-- Bảng khóa học
CREATE TABLE Courses(
   course_id INT PRIMARY KEY,
   course_name VARCHAR(200),
   price DECIMAL(10,2),
   duration INT,
   statuss VARCHAR(100)
);
-- Bảng khóa học
CREATE TABLE Enrollments(
   enrollment_id INT PRIMARY KEY,
   student_id INT,
   course_id INT,
   enrollment_date VARCHAR(200),
   statuss VARCHAR(100),
   FOREIGN KEY (student_id) REFERENCES Students(student_id),
   FOREIGN KEY (course_id) REFERENCES Courses(course_id)
);
-- Bảng thanh toán
CREATE TABLE Payments(
   payment_id INT PRIMARY KEY,
   enrollment_id INT,
   amount DECIMAL(10,2),
   payment_date VARCHAR(200),
   payment_method VARCHAR(200),
   FOREIGN KEY (enrollment_id) REFERENCES Enrollments(enrollment_id)
);
-- Dữ liệu học viên
INSERT INTO Students VALUE
("1","Nguyen Van A","anv@gmail.com","901111111",5000000),
("2","Tran Thi B","btt@gmail.com","902222222",0),
("3","Le Van C","cle@yahoo.com","903333333",1200000),
("4","Pham Minh D","dpham@hotmail.comm","904444444",200000),
("5","Hoang Anh E","ehoang@gmail.com","905555555",10000000);
-- Dữ liệu hồ sơ chi tiết
INSERT INTO Student_Profiles VALUE
("101","1","Ha Noi","University","Yeu thich lap trinh"),
("102","2","Da Nang","High School","Muon hoc thiet ke"),
("103","3","HCM","Master","Chuyen gia du lieu"),
("104","4","Can Tho","College","Nguoi moi bat dau"),
("105","5","Hai Phong","PhD","Nghien cuu sinh");
-- Dữ liệu khóa học
INSERT INTO Courses VALUE
("1","Fullstack Java",2000000,40,"Active"),
("2","Python for Data Science",1500000,30,"Active"),
("3","ReactJS Advanced",1200000,20,"Inactive"),
("4","Graphic Design Basic",800000,15,"Active"),
("5","MySQL Database Master",500000,10,"Active");
-- Dữ liệu đăng ký
INSERT INTO enrollments VALUE
(1001,1,1,"10/15/2023","Active"),
(1002,2,4,"11/20/2023","Active"),
(1003,1,2,"1/5/2024","Pending"),
(1004,3,5,"12/12/2023","Cancelled"),
(1005,4,1,"1/18/2024","Active");
-- Dữ liệu thanh toán
INSERT INTO payments VALUE
(501,1001,2000000,10/15/2023,"Banking"),
(502,1002,800000,11/20/2023,"Credit Card"),
(503,1005,2000000,1/18/2024,"Wallet"),
(504,1004,500000,12/12/2023,"Banking"),
(505,1001,0,10/16/2023,"Voucher");
-- Update giảm giá 10%
UPDATE Courses
SET price = price * 0.9
WHERE statuss = "Inactive";
-- Delete bản ghi có trạng thái cancel
DELETE FROM Payments WHERE enrollment_id IN (
SELECT enrollment_id FROM Enrollments WHERE statuss = "Cancelled" AND enrollment_date NOT LIKE "%/2024");
DELETE FROM Enrollments
WHERE statuss = "Cancelled"
AND enrollment_date NOT LIKE "%/2024";
-- Lấy danh sách khóa học giá lớn hơn 1.000.000 VNĐ và thời lượng trên 30 giờ.
SELECT course_name, price ,duration FROM Courses 
WHERE price > 1000000 and duration>30;
-- Tìm thông tin học viên có email thuộc tên miền '@gmail.com' và số dư tài khoản > 500.000
SELECT full_name,email FROM Students
WHERE balance > 500000 and email LIKE "%@gmail.com";
-- Hiển thị Top 3 khóa học có giá cao nhất, sắp xếp giảm dần
SELECT * FROM Courses ORDER BY PRICE DESC LIMIT 3 OFFSET 1;
-- Hiển thị các thông tin có trạng thái là 'Active'
SELECT s.full_name,c.course_name,e.enrollment_date,e.statuss
FROM enrollments e
JOIN Students s ON e.student_id = s.student_id
JOIN Courses c ON e.course_id = c.course_id
WHERE e.statuss = "Active";
-- Hiển thị tổng doanh thu của phương thức có tổng doanh thu > 2.000.000
SELECT payment_method, SUM(amount) AS total_amount
FROM payments GROUP BY payment_method;
-- Thông tin khóa học chưa có sinh viên nào đăng ký
SELECT c.course_name FROM enrollments e
JOIN Courses c ON e.course_id = c.course_id
WHERE c.course_id;
-- Tạo view
CREATE VIEW vw_student_enrollments AS
SELECT s.student_id, s.full_name, COUNT(e.enrollment_id) AS total_active_course,
SUM(p.amount) AS total_paid_amount
FROM Students s
LEFT JOIN Enrollments e ON s.student_id = e.student_id AND e.statuss = "Active"
LEFT JOIN Payments p ON e.enrollment_id = p.enrollment_id
GROUP BY s.student_id, s.full_name;
SELECT * FROM vw_student_enrollments;
-- Tạo index
CREATE INDEX idx_student_email ON Students(email);
-- Trigger trg_after_payment_insert
DELIMITER $$
CREATE TRIGGER trg_after_payment_insert AFTER INSERT ON Payments
FOR EACH ROW
BEGIN UPDATE Enrollments SET statuss = "Active" WHERE enrollment_id = NEW.enrollment_id;
END $$

DELIMITER ;
-- Trigger trg_prevent_duplicate_enrollment
DELIMITER $$
CREATE TRIGGER trg_prevent_duplicate_enrollment BEFORE INSERT ON Enrollments
FOR EACH ROW
BEGIN IF EXISTS(
SELECT 1 FROM Enrollmemts WHERE student_id =  NEW.student_id AND course_id = NEW.course_id
AND statuss IN ("Pending","Active")
) THEN SIGNAL SQLSTATE "45000"
SET MESSAGE_TEXT = "Học viên đã đăng ký khóa học này rồi!";
END IF;
END$$
DELIMITER ;
SET SQL_SAFE_UPDATES = 1;