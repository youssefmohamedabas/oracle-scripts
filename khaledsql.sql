
CREATE DIRECTORY data_dir AS 'C:\oracle\data';
GRANT READ, WRITE ON DIRECTORY data_dir TO your_user;

CREATE TABLE employees_ext (
    emp_id      NUMBER,
    first_name  VARCHAR2(50),
    last_name   VARCHAR2(50),
    salary      NUMBER(8,2),
    dept_id     NUMBER(3)
)
ORGANIZATION EXTERNAL (
    TYPE ORACLE_LOADER
    DEFAULT DIRECTORY data_dir
    ACCESS PARAMETERS (
        RECORDS DELIMITED BY NEWLINE
        FIELDS TERMINATED BY ','
        MISSING FIELD VALUES ARE NULL
    )
    LOCATION ('employees.csv')
)
REJECT LIMIT UNLIMITED;

INSERT INTO employees (emp_id, first_name, last_name, salary, dept_id)
SELECT emp_id, first_name, last_name, salary, dept_id
FROM employees_ext;

------------------------------------------------------------
----create synonym ---
CREATE SYNONYM emp FOR employees;
----drop synonym -----
DROP SYNONYM emp;
-----------------------------------------------------------

-----إنشاء View------
CREATE VIEW emp_view AS
SELECT emp_id, first_name, salary
FROM employees
WHERE salary > 2000;
---------- تعديل view---
CREATE OR REPLACE VIEW emp_view AS
SELECT emp_id, first_name, last_name, dept_id
FROM employees;
----------حذف View------
DROP VIEW emp_view;
----------------------------------------------------------------
-------------تعديل جدول (ALTER TABLE)--------

----------إضافة عمود-------------
ALTER TABLE employees ADD (email VARCHAR2(100));
----------تعديل نوع العمود----------
ALTER TABLE employees MODIFY (salary NUMBER(10,2));
------------حذف عمود------------
ALTER TABLE employees DROP COLUMN email;
-------------إضافة Constraint--------
ALTER TABLE employees
ADD CONSTRAINT emp_hire_chk CHECK (hire_date > TO_DATE('01-01-2000','DD-MM-YYYY'));
-------------حذف/تعديل Constraint------
ALTER TABLE employees DROP CONSTRAINT emp_hire_chk;
ALTER TABLE employees ADD CONSTRAINT emp_hire_chk CHECK (hire_date > SYSDATE - 3650);
----------------------------------------------------------------------
--------إنشاء جدول (Table) مع Constraints------
CREATE TABLE employees (
    emp_id      NUMBER(5),
    first_name  VARCHAR2(50) NOT NULL,
    last_name   VARCHAR2(50),
    hire_date   DATE DEFAULT SYSDATE,
    salary      NUMBER(8,2) CHECK (salary > 0),
    dept_id     NUMBER(3),

    CONSTRAINT emp_pk PRIMARY KEY (emp_id),
    CONSTRAINT emp_unq UNIQUE (first_name, last_name),
    CONSTRAINT emp_dept_fk FOREIGN KEY (dept_id)
        REFERENCES departments (department_id),
    CONSTRAINT emp_sal_chk CHECK (salary >= 1000)
);
-------------------------------------------------------------------------
-----seq----
CREATE SEQUENCE patient_seq
START WITH 1000
INCREMENT BY 1
NOCACHE
NOCYCLE;

-----UPDATE------
UPDATE employees
SET salary = salary * 1.1
WHERE dept_id = 10;
------------------
UPDATE employees
SET salary = salary + 500,
    dept_id = 20
WHERE emp_id = 101;
----------------------------------------------------------------------------
-------Insert----
INSERT INTO employees
VALUES (102, 'Ali', 'Hassan', SYSDATE, 6000, 20);
------------------
INSERT INTO employees (emp_id, first_name, last_name, salary, dept_id)
SELECT employee_id, first_name, last_name, salary, department_id
FROM hr.employees
WHERE department_id = 50;




/*

⚠️ ملاحظات:

ما تقدرش تقلل حجم العمود لو فيه بيانات أكبر من الحجم الجديد.

ما ينفعش تعدل نوع العمود من رقم → نص لو فيه بيانات غير قابلة للتحويل.
ملاحظات:

ما تقدرش تعدل في عمود مشارك في PRIMARY KEY لو فيه قيود مرجعية عليه في جدول تاني إلا لو FOREIGN KEY عنده ON UPDATE CASCADE (وده مش مدعوم في Oracle مباشرة).

ما ينفعش تعدل على View معقدة (فيها GROUP BY أو JOIN).
View بسيطة (عمود واحد/جدول واحد) → ينفع تعمل عليها INSERT/UPDATE/DELETE.

View معقدة (فيها JOIN, GROUP BY, DISTINCT) → تبقى للعرض فقط
*/

-----------------------------------------------------------------------
------- last 3 monthes----
SELECT employee_id, first_name, last_name, hire_date
FROM employees
WHERE hire_date >= ADD_MONTHS(
    (SELECT MAX(hire_date) FROM employees), -3
)
ORDER BY hire_date DESC;

---------------Case 2: الموظف اللي بياخد أعلى مرتب في كل قسم-----

SELECT e.department_id, e.employee_id, e.last_name, e.salary
FROM employees e
WHERE e.salary = (
    SELECT MAX(salary)
    FROM employees
    WHERE department_id = e.department_id
);
--------------الموظفين اللي مرتباتهم أعلى من المدير-------------

SELECT e.employee_id, e.last_name, e.salary, m.salary AS manager_salary
FROM employees e
JOIN employees m ON e.manager_id = m.employee_id
WHERE e.salary > m.salary;
----------------أعلى 5 مرتبات---------------
SELECT *
FROM (
    SELECT employee_id, last_name, salary
    FROM employees
    ORDER BY salary DESC
)
WHERE ROWNUM <= 5;
--
SELECT employee_id, last_name, salary
FROM employees
ORDER BY salary DESC
FETCH FIRST 5 ROWS ONLY;
---------------------------------------

CREATE SEQUENCE patient_seq
START WITH 1
INCREMENT BY 1
NOCACHE
NOCYCLE; 
CREATE SEQUENCE doctor_seq
START WITH 1
INCREMENT BY 1
NOCACHE
NOCYCLE; 
CREATE SEQUENCE treatment_seq
START WITH 1
INCREMENT BY 1
NOCACHE
NOCYCLE; 

CREATE SEQUENCE appointment_seq
START WITH 1
INCREMENT BY 1
NOCACHE
NOCYCLE; 

CREATE SEQUENCE prescription_seq
START WITH 1
INCREMENT BY 1
NOCACHE
NOCYCLE; 

CREATE SEQUENCE bill_seq
START WITH 1
INCREMENT BY 1
NOCACHE
NOCYCLE; 
CREATE SEQUENCE medicines_seq
START WITH 1
INCREMENT BY 1
NOCACHE
NOCYCLE; 

Create table PATIENTS
(   patient_id      NUMBER default  patient_seq.nextval,
    first_name  VARCHAR2(50) not null,
    last_name   VARCHAR2(50) not null,
    date_of_birth  date  not null,
    gender     varchar2(10),
    phone_number varchar2(15),
    address varchar2(200),
    created_at date default sysdate,
    
   CONSTRAINT patient_id_pk PRIMARY KEY (patient_id),
   CONSTRAINT patien_gender_chk CHECK (gender in ('male','female'))
  
);
  
  
  
  Create table doctors
(   
    doctor_id      NUMBER default  doctor_seq.nextval,
    first_name  VARCHAR2(50) not null,
    last_name   VARCHAR2(50) not null,
    specialziation   VARCHAR2(100) ,
     email varchar2(100)  ,
    phone_number varchar2(15),
    hire_date date default sysdate,
    
   CONSTRAINT doctor_id_pk PRIMARY KEY (doctor_id),
    CONSTRAINT doctor_email_pk unique (email)

  );


 Create table appointments
(   appointment_id      NUMBER default  appointment_seq.nextval,
    patient_id  number not null,
    doctor_id   number not null,
    appointment_date   date not null ,
    status varchar2(20) ,
    notes varchar2(500),
    
   CONSTRAINT appointment_id_pk PRIMARY KEY (appointment_id),
   CONSTRAINT patient_id_fk foreign key  (patient_id) references PATIENTS(patient_id),
   CONSTRAINT doctor_id_fk foreign key  (doctor_id) references doctors(doctor_id),
   CONSTRAINT status_chk CHECK (status in ('Scheduled','Completed','Cancelled'))

  );
  
  
  
  
  
  Create table treatments
(   treatment_id      NUMBER default  treatment_seq.nextval,
    appointment_id  number not null,
    treatment_type   varchar2(100) ,
    description   varchar2(500)  ,
    cost number(10,2) check (cost>0) ,
    
    
   CONSTRAINT treatment_id_pk PRIMARY KEY (treatment_id),
   CONSTRAINT appointment_id_treat_fk foreign key  (appointment_id) references appointments(appointment_id)
   


  );
  
    Create table medicines
(   medicine_id      NUMBER default  medicines_seq.nextval,
    name  varchar2(100) not null,
    manaufacturer   varchar2(100) ,
    price number(10,2) check (price > 0),
    stock_quantity  number default 0,

    
   CONSTRAINT medicine_pk PRIMARY KEY (medicine_id)
   
  );
  
      Create table prescriptions
(   
    prescription_id      NUMBER default  prescription_seq.nextval,
    medicine_id      NUMBER not null,
    appointment_id      NUMBER not null,
    quantity number not null check (quantity > 0),
    dosage  varchar2(100),
    
    
   CONSTRAINT prescription_pk PRIMARY KEY (prescription_id),
    CONSTRAINT appointment_id_prescription_fk foreign key  (appointment_id) references appointments(appointment_id),
   CONSTRAINT medicine_id_pk foreign key  (medicine_id) references medicines(medicine_id)

  );
  
        Create table bills
(   
    bill_id      NUMBER default  bill_seq.nextval,
    appointment_id      NUMBER not null,
    total_amount number(10,2) check (total_amount > 0),
    payment_status  varchar2(20) check(payment_status in ('paid','unpaid','pending')),
    payment_date date,

    
   CONSTRAINT bill_pk PRIMARY KEY (bill_id),
    CONSTRAINT appointment_id_bill_fk foreign key  (appointment_id) references appointments(appointment_id)
  );
  
  
  select * from PATIENTS
  drop sequence patient_seq
truncate table PATIENTS

  INSERT INTO PATIENTS (FIRST_NAME, LAST_NAME, DATE_OF_BIRTH, GENDER, PHONE_NUMBER, ADDRESS)
VALUES ('Ali', 'Hassan', DATE '1985-03-12', lower('Male'), '0101234567', 'Cairo, Egypt');
INSERT INTO PATIENTS (FIRST_NAME, LAST_NAME, DATE_OF_BIRTH, GENDER, PHONE_NUMBER, ADDRESS)
VALUES ('Mona', 'Youssef', DATE '1990-07-25', 'female', '0109876543', 'Giza, Egypt');
INSERT INTO PATIENTS (FIRST_NAME, LAST_NAME, DATE_OF_BIRTH, GENDER, PHONE_NUMBER, ADDRESS)
VALUES ('Omar', 'Khaled', DATE '1975-11-02', 'male', '0112233445', 'Alexandria, Egypt');
INSERT INTO PATIENTS (FIRST_NAME, LAST_NAME, DATE_OF_BIRTH, GENDER, PHONE_NUMBER, ADDRESS)
VALUES ('Sara', 'Mahmoud', DATE '2000-05-18', 'female', '0123344556', 'Mansoura, Egypt');
INSERT INTO PATIENTS (FIRST_NAME, LAST_NAME, DATE_OF_BIRTH, GENDER, PHONE_NUMBER, ADDRESS)
VALUES ('Youssef', 'Adel', DATE '1968-09-30', 'male', '0109988776', 'Tanta, Egypt');
INSERT INTO PATIENTS (FIRST_NAME, LAST_NAME, DATE_OF_BIRTH, GENDER, PHONE_NUMBER, ADDRESS)
VALUES ('Nader', 'Nabil', DATE '1971-03-16', 'male', '01005052695', 'Giza, Egypt');


select * from DOCTORS
  drop sequence DOCTOR_seq
truncate table DOCTORS

INSERT INTO DOCTORS (FIRST_NAME, LAST_NAME, specialziation, PHONE_NUMBER, EMAIL)
VALUES ('Ahmed', 'Fathy', 'Cardiologist', '0102222333', 'ahmed.fathy@hospital.com');
INSERT INTO DOCTORS (FIRST_NAME, LAST_NAME, specialziation, PHONE_NUMBER, EMAIL)
VALUES ('Noura', 'Ibrahim', 'Dermatologist', '0104444555', 'noura.ibrahim@hospital.com');
INSERT INTO DOCTORS (FIRST_NAME, LAST_NAME, specialziation, PHONE_NUMBER, EMAIL)
VALUES ('Karim', 'Ali', 'Orthopedic', '0111111222', 'karim.ali@hospital.com');
INSERT INTO DOCTORS (FIRST_NAME, LAST_NAME, specialziation, PHONE_NUMBER, EMAIL)
VALUES ('Marwan', 'Ayman', 'Orthopedic', '01133344455', 'marwan.ayman@hospital.com');
INSERT INTO DOCTORS (FIRST_NAME, LAST_NAME, specialziation, PHONE_NUMBER, EMAIL)
VALUES ('Laila', 'Mostafa', 'Pediatrician', '0125555666', 'laila.mostafa@hospital.com');
INSERT INTO DOCTORS (FIRST_NAME, LAST_NAME, specialziation, PHONE_NUMBER, EMAIL)
VALUES ('Hany', 'Samir', 'General Practitioner', '0109999000', 'hany.samir@hospital.com');


select * from APPOINTMENTS
  drop sequence APPOINTMENT_seq

truncate table APPOINTMENTS

INSERT INTO APPOINTMENTS (PATIENT_ID, DOCTOR_ID, APPOINTMENT_DATE, STATUS, NOTES)
VALUES (1, 1, DATE '2025-08-20', 'Completed', 'Routine heart check');
INSERT INTO APPOINTMENTS (PATIENT_ID, DOCTOR_ID, APPOINTMENT_DATE, STATUS, NOTES)
VALUES (2, 2, DATE '2025-08-21', 'Scheduled', 'Skin rash treatment');
INSERT INTO APPOINTMENTS (PATIENT_ID, DOCTOR_ID, APPOINTMENT_DATE, STATUS, NOTES)
VALUES (3, 6, DATE '2025-08-15', 'Completed', 'Knee pain follow-up');
INSERT INTO APPOINTMENTS (PATIENT_ID, DOCTOR_ID, APPOINTMENT_DATE, STATUS, NOTES)
VALUES (4, 4, DATE '2025-08-22', 'Scheduled', 'Child vaccination');
INSERT INTO APPOINTMENTS (PATIENT_ID, DOCTOR_ID, APPOINTMENT_DATE, STATUS, NOTES)
VALUES (5, 5, DATE '2025-08-10', 'Completed', 'General health check');
INSERT INTO APPOINTMENTS (PATIENT_ID, DOCTOR_ID, APPOINTMENT_DATE, STATUS, NOTES)
VALUES (6, 6, DATE '2025-08-10', 'Scheduled', 'General health check');
INSERT INTO APPOINTMENTS (PATIENT_ID, DOCTOR_ID, APPOINTMENT_DATE, STATUS, NOTES)
VALUES (2, 3, DATE '2025-08-25', 'Scheduled', 'Orthopedic consultation');
INSERT INTO APPOINTMENTS (PATIENT_ID, DOCTOR_ID, APPOINTMENT_DATE, STATUS, NOTES)
VALUES (3, 2, DATE '2025-08-26', 'Scheduled', 'Skin rash follow-up');
INSERT INTO APPOINTMENTS (PATIENT_ID, DOCTOR_ID, APPOINTMENT_DATE, STATUS, NOTES)
VALUES (4, 5, DATE '2025-08-28', 'Scheduled', 'Pediatric check-up');

select * from TREATMENTS
  drop sequence medicines_seq

truncate table medicines
INSERT INTO TREATMENTS (APPOINTMENT_ID, TREATMENT_TYPE, DESCRIPTION, COST)
VALUES (1, 'ECG Test', 'Electrocardiogram for heart check', 500);
INSERT INTO TREATMENTS (APPOINTMENT_ID, TREATMENT_TYPE, DESCRIPTION, COST)
VALUES (2, 'Skin Therapy', 'Topical cream application', 300);
INSERT INTO TREATMENTS (APPOINTMENT_ID, TREATMENT_TYPE, DESCRIPTION, COST)
VALUES (3, 'X-Ray', 'Knee joint X-ray', 700);
INSERT INTO TREATMENTS (APPOINTMENT_ID, TREATMENT_TYPE, DESCRIPTION, COST)
VALUES (4, 'Vaccination', 'MMR vaccine dose', 200);
INSERT INTO TREATMENTS (APPOINTMENT_ID, TREATMENT_TYPE, DESCRIPTION, COST)
VALUES (5, 'Blood Test', 'Routine blood work', 250);
INSERT INTO TREATMENTS (APPOINTMENT_ID, TREATMENT_TYPE, DESCRIPTION, COST)
VALUES (2, 'Laser Therapy', 'Advanced skin laser treatment', 2000);
INSERT INTO TREATMENTS (APPOINTMENT_ID, TREATMENT_TYPE, DESCRIPTION, COST)
VALUES (3, 'Surgery', 'Minor knee surgery', 5000);
INSERT INTO TREATMENTS (APPOINTMENT_ID, TREATMENT_TYPE, DESCRIPTION, COST)
VALUES (4, 'Flu Shot', 'Influenza vaccine dose', 150);
INSERT INTO TREATMENTS (APPOINTMENT_ID, TREATMENT_TYPE, DESCRIPTION, COST)
VALUES (5, 'CT Scan', 'Full body CT scan', 3500);


select * from MEDICINES

INSERT INTO MEDICINES (NAME, manaufacturer, PRICE, STOCK_QUANTITY)
VALUES ('Paracetamol', 'PharmaEgypt', 20, 100);
INSERT INTO MEDICINES (NAME, manaufacturer, PRICE, STOCK_QUANTITY)
VALUES ('Amoxicillin', 'GlobalPharma', 50, 200);
INSERT INTO MEDICINES (NAME, manaufacturer, PRICE, STOCK_QUANTITY)
VALUES ('Vitamin D', 'HealthCorp', 30, 150);
INSERT INTO MEDICINES (NAME, manaufacturer, PRICE, STOCK_QUANTITY)
VALUES ('Ibuprofen', 'MedLife', 40, 120);
INSERT INTO MEDICINES (NAME, manaufacturer, PRICE, STOCK_QUANTITY)
VALUES ('Insulin', 'BioMed', 150, 80);

select * from PRESCRIPTIONS
INSERT INTO PRESCRIPTIONS (APPOINTMENT_ID, MEDICINE_ID, QUANTITY, DOSAGE)
VALUES (1, 1, 2, '500mg twice daily');
INSERT INTO PRESCRIPTIONS (APPOINTMENT_ID, MEDICINE_ID, QUANTITY, DOSAGE)
VALUES (2, 4, 1, '200mg once daily');
INSERT INTO PRESCRIPTIONS (APPOINTMENT_ID, MEDICINE_ID, QUANTITY, DOSAGE)
VALUES (3, 2, 1, '500mg three times daily');
INSERT INTO PRESCRIPTIONS (APPOINTMENT_ID, MEDICINE_ID, QUANTITY, DOSAGE)
VALUES (4, 3, 1, '1 tablet once daily');
INSERT INTO PRESCRIPTIONS (APPOINTMENT_ID, MEDICINE_ID, QUANTITY, DOSAGE)
VALUES (5, 5, 1, 'Inject 10 units daily');
INSERT INTO PRESCRIPTIONS (APPOINTMENT_ID, MEDICINE_ID, QUANTITY, DOSAGE)
VALUES (2, 1, 1, '500mg once daily');
INSERT INTO PRESCRIPTIONS (APPOINTMENT_ID, MEDICINE_ID, QUANTITY, DOSAGE)
VALUES (3, 1, 2, '500mg twice daily');
INSERT INTO PRESCRIPTIONS (APPOINTMENT_ID, MEDICINE_ID, QUANTITY, DOSAGE)
VALUES (4, 2, 1, '500mg twice daily');
INSERT INTO PRESCRIPTIONS (APPOINTMENT_ID, MEDICINE_ID, QUANTITY, DOSAGE)
VALUES (5, 2, 2, '500mg three times daily');
INSERT INTO PRESCRIPTIONS (APPOINTMENT_ID, MEDICINE_ID, QUANTITY, DOSAGE)
VALUES (1, 3, 1, '1 tablet daily');
INSERT INTO PRESCRIPTIONS (APPOINTMENT_ID, MEDICINE_ID, QUANTITY, DOSAGE)
VALUES (2, 4, 2, '400mg twice daily');
INSERT INTO PRESCRIPTIONS (APPOINTMENT_ID, MEDICINE_ID, QUANTITY, DOSAGE)
VALUES (3, 4, 1, '400mg once daily');


INSERT INTO BILLS (APPOINTMENT_ID, TOTAL_AMOUNT, PAYMENT_STATUS, PAYMENT_DATE)
VALUES (1, 500, 'paid', DATE '2025-08-20');
INSERT INTO BILLS (APPOINTMENT_ID, TOTAL_AMOUNT, PAYMENT_STATUS, PAYMENT_DATE)
VALUES (2, 300, 'pending', NULL);
INSERT INTO BILLS (APPOINTMENT_ID, TOTAL_AMOUNT, PAYMENT_STATUS, PAYMENT_DATE)
VALUES (3, 700, 'paid', DATE '2025-08-15');
INSERT INTO BILLS (APPOINTMENT_ID, TOTAL_AMOUNT, PAYMENT_STATUS, PAYMENT_DATE)
VALUES (4, 200, 'unpaid', NULL);
INSERT INTO BILLS (APPOINTMENT_ID, TOTAL_AMOUNT, PAYMENT_STATUS, PAYMENT_DATE)
VALUES (5, 250, 'paid', DATE '2025-08-10');

/*******1*****/
SELECT *
FROM Patients p
LEFT JOIN Appointments a ON p.patient_id=a.patient_id
JOIN Doctors d ON d.doctor_id=a.doctor_id;

/*******2*****/
SELECT MAX(Cost),treatment_type
FROM Treatments
group by treatment_type

/******3******/
SELECT d.doctor_id
FROM Doctors d 
WHERE d.doctor_id NOT IN (SELECT DISTINCT a.Doctor_id FROM Appointments a);

/******4*****/
SELECT  p.*,a.*
FROM Patients p
JOIN Appointments a ON p.patient_id=a.patient_id
WHERE a.status='Scheduled' AND 
a.patient_id NOT IN (
SELECT DISTINCT w.patient_id 
from appointments w join treatments t on t.appointment_id=w.appointment_id
);

--------------
select medicine_id,count (*) as top
from prescriptions 
group by medicine_id
order by top desc
 fetch first 3 rows only ;
 --------------
 select d.doctor_id ,sum(b.total_amount)
 from doctors d 
    left  join appointments a on d.doctor_id=a.doctor_id
     join bills b on a.appointment_id=b.appointment_id
     where b.payment_status ='paid'
     group by d.doctor_id;

-----------------
