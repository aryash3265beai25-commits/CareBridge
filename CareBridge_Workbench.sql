DROP DATABASE IF EXISTS CareBridgeDB;
CREATE DATABASE CareBridgeDB
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE CareBridgeDB;

CREATE TABLE Patient (
    PatientID   BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    FirstName   VARCHAR(80)     NOT NULL,
    LastName    VARCHAR(80)     NOT NULL,
    DateOfBirth DATE            NOT NULL,
    Gender      VARCHAR(30)     NOT NULL,
    Email       VARCHAR(254)    NOT NULL,
    Address     VARCHAR(300)    NULL,
    BloodGroup  VARCHAR(3)      NULL,
    PRIMARY KEY (PatientID),
    CONSTRAINT uq_patient_email UNIQUE (Email),
    CONSTRAINT chk_patient_bloodgroup CHECK (
        BloodGroup IN ('A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-')
    )
) ENGINE=InnoDB;

CREATE TABLE PatientContact (
    PatientID     BIGINT UNSIGNED NOT NULL,
    ContactNumber VARCHAR(20)     NOT NULL,
    PRIMARY KEY (PatientID, ContactNumber),
    CONSTRAINT fk_patientcontact_patient
        FOREIGN KEY (PatientID) REFERENCES Patient(PatientID)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Hospital (
    HospitalID      BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    Name            VARCHAR(160)    NOT NULL,
    Street          VARCHAR(160)    NOT NULL,
    City            VARCHAR(100)    NOT NULL,
    State           VARCHAR(100)    NOT NULL,
    Pincode         VARCHAR(10)     NOT NULL,
    Is24x7Emergency BOOLEAN         NOT NULL DEFAULT FALSE,
    PRIMARY KEY (HospitalID)
) ENGINE=InnoDB;

CREATE TABLE Department (
    DepartmentID   BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    HospitalID     BIGINT UNSIGNED NOT NULL,
    SpecialityName VARCHAR(100)    NOT NULL,
    Description    TEXT            NULL,
    PRIMARY KEY (DepartmentID),
    CONSTRAINT uq_department_hospital_speciality UNIQUE (HospitalID, SpecialityName),
    CONSTRAINT fk_department_hospital
        FOREIGN KEY (HospitalID) REFERENCES Hospital(HospitalID)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Doctor (
    DoctorID          BIGINT UNSIGNED  NOT NULL AUTO_INCREMENT,
    FirstName         VARCHAR(80)      NOT NULL,
    LastName          VARCHAR(80)      NOT NULL,
    YearsOfExperience TINYINT UNSIGNED NOT NULL,
    ConsultationFee   DECIMAL(10,2)    NOT NULL,
    DepartmentID      BIGINT UNSIGNED  NOT NULL,
    PRIMARY KEY (DoctorID),
    CONSTRAINT chk_doctor_experience CHECK (YearsOfExperience >= 0),
    CONSTRAINT chk_doctor_fee CHECK (ConsultationFee >= 0),
    CONSTRAINT fk_doctor_department
        FOREIGN KEY (DepartmentID) REFERENCES Department(DepartmentID)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE DoctorQualification (
    DoctorID      BIGINT UNSIGNED NOT NULL,
    Qualification VARCHAR(150)    NOT NULL,
    PRIMARY KEY (DoctorID, Qualification),
    CONSTRAINT fk_doctorqualification_doctor
        FOREIGN KEY (DoctorID) REFERENCES Doctor(DoctorID)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Bed (
    HospitalID BIGINT UNSIGNED          NOT NULL,
    BedNumber  VARCHAR(20)              NOT NULL,
    WardType   VARCHAR(80)              NOT NULL,
    Status     ENUM('Free', 'Occupied') NOT NULL DEFAULT 'Free',
    PRIMARY KEY (HospitalID, BedNumber),
    CONSTRAINT fk_bed_hospital
        FOREIGN KEY (HospitalID) REFERENCES Hospital(HospitalID)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Appointment (
    AppointmentID   BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    PatientID       BIGINT UNSIGNED NOT NULL,
    DoctorID        BIGINT UNSIGNED NOT NULL,
    AppointmentDate DATE            NOT NULL,
    TimeSlot        TIME            NOT NULL,
    Mode            ENUM('Video Consult', 'Chat Consult', 'In-person') NOT NULL,
    Status          ENUM('Scheduled', 'Completed', 'Cancelled', 'No-show') NOT NULL DEFAULT 'Scheduled',
    PRIMARY KEY (AppointmentID),
    CONSTRAINT fk_appointment_patient
        FOREIGN KEY (PatientID) REFERENCES Patient(PatientID)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT fk_appointment_doctor
        FOREIGN KEY (DoctorID) REFERENCES Doctor(DoctorID)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Consultation (
    ConsultationID   BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    AppointmentID    BIGINT UNSIGNED NOT NULL,
    ConsultationDate DATETIME        NOT NULL,
    Complaint        TEXT            NOT NULL,
    Diagnosis        TEXT            NULL,
    AdviceNotes      TEXT            NULL,
    Mode             ENUM('Video Consult', 'Chat Consult', 'In-person') NOT NULL,
    PRIMARY KEY (ConsultationID),
    CONSTRAINT uq_consultation_appointment UNIQUE (AppointmentID),
    CONSTRAINT fk_consultation_appointment
        FOREIGN KEY (AppointmentID) REFERENCES Appointment(AppointmentID)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Prescription (
    PrescriptionID BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    ConsultationID BIGINT UNSIGNED NOT NULL,
    DateIssued     DATE            NOT NULL,
    FollowUpDate   DATE            NULL,
    PRIMARY KEY (PrescriptionID),
    CONSTRAINT uq_prescription_consultation UNIQUE (ConsultationID),
    CONSTRAINT fk_prescription_consultation
        FOREIGN KEY (ConsultationID) REFERENCES Consultation(ConsultationID)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Medicine (
    MedicineID   BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    Name         VARCHAR(160)    NOT NULL,
    Composition  VARCHAR(255)    NOT NULL,
    Manufacturer VARCHAR(160)    NULL,
    PRIMARY KEY (MedicineID),
    CONSTRAINT uq_medicine_name_composition UNIQUE (Name, Composition)
) ENGINE=InnoDB;

CREATE TABLE PrescriptionItem (
    PrescriptionID BIGINT UNSIGNED NOT NULL,
    MedicineID     BIGINT UNSIGNED NOT NULL,
    Dosage         VARCHAR(100)    NOT NULL,
    Frequency      VARCHAR(100)    NOT NULL,
    Duration       VARCHAR(100)    NOT NULL,
    PRIMARY KEY (PrescriptionID, MedicineID),
    CONSTRAINT fk_prescriptionitem_prescription
        FOREIGN KEY (PrescriptionID) REFERENCES Prescription(PrescriptionID)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT fk_prescriptionitem_medicine
        FOREIGN KEY (MedicineID) REFERENCES Medicine(MedicineID)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE SOSReport (
    SOSReportID          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    PatientID            BIGINT UNSIGNED NOT NULL,
    HospitalID           BIGINT UNSIGNED NOT NULL,
    ReportedAt           DATETIME        NOT NULL,
    PhotoReference       VARCHAR(500)    NULL,
    Latitude             DECIMAL(9,6)    NOT NULL,
    Longitude            DECIMAL(9,6)    NOT NULL,
    Status               ENUM('Reported', 'Dispatched', 'Resolved') NOT NULL DEFAULT 'Reported',
    DistanceAtDispatchKm DECIMAL(8,2)    NOT NULL,
    PRIMARY KEY (SOSReportID),
    CONSTRAINT chk_sosreport_latitude CHECK (Latitude BETWEEN -90 AND 90),
    CONSTRAINT chk_sosreport_longitude CHECK (Longitude BETWEEN -180 AND 180),
    CONSTRAINT chk_sosreport_distance CHECK (DistanceAtDispatchKm >= 0),
    CONSTRAINT fk_sosreport_patient
        FOREIGN KEY (PatientID) REFERENCES Patient(PatientID)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT fk_sosreport_hospital
        FOREIGN KEY (HospitalID) REFERENCES Hospital(HospitalID)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Ambulance (
    AmbulanceID         BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    HospitalID          BIGINT UNSIGNED NOT NULL,
    RegistrationNumber  VARCHAR(30)     NOT NULL,
    DriverName          VARCHAR(160)    NOT NULL,
    CurrentAvailability BOOLEAN         NOT NULL DEFAULT TRUE,
    PRIMARY KEY (AmbulanceID),
    CONSTRAINT uq_ambulance_registration UNIQUE (RegistrationNumber),
    CONSTRAINT fk_ambulance_hospital
        FOREIGN KEY (HospitalID) REFERENCES Hospital(HospitalID)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE AmbulanceDispatch (
    DispatchID   BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    AmbulanceID  BIGINT UNSIGNED NOT NULL,
    SOSReportID  BIGINT UNSIGNED NOT NULL,
    DispatchTime DATETIME        NOT NULL,
    ReleasedAt   DATETIME        NULL,
    PRIMARY KEY (DispatchID),
    CONSTRAINT fk_ambulancedispatch_ambulance
        FOREIGN KEY (AmbulanceID) REFERENCES Ambulance(AmbulanceID)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT fk_ambulancedispatch_sosreport
        FOREIGN KEY (SOSReportID) REFERENCES SOSReport(SOSReportID)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE OR REPLACE VIEW vw_hospital_bed_availability AS
SELECT h.HospitalID,
       h.Name AS HospitalName,
       h.City,
       h.Is24x7Emergency,
       COUNT(b.BedNumber) AS TotalBedCapacity,
       COALESCE(SUM(CASE WHEN b.Status = 'Free' THEN 1 ELSE 0 END), 0) AS TotalAvailableBeds,
       COALESCE(SUM(CASE WHEN b.Status = 'Occupied' THEN 1 ELSE 0 END), 0) AS OccupiedBeds
FROM Hospital h
LEFT JOIN Bed b ON b.HospitalID = h.HospitalID
GROUP BY h.HospitalID, h.Name, h.City, h.Is24x7Emergency;

CREATE OR REPLACE VIEW vw_doctor_workload_summary AS
SELECT d.DoctorID,
       CONCAT(d.FirstName, ' ', d.LastName) AS DoctorName,
       dep.SpecialityName,
       h.Name AS HospitalName,
       COUNT(DISTINCT CASE
           WHEN a.AppointmentDate = CURDATE() AND a.Status = 'Scheduled' THEN a.AppointmentID
       END) AS TodaysWaitingCount,
       COUNT(DISTINCT CASE
           WHEN c.ConsultationID IS NOT NULL THEN a.PatientID
       END) AS TotalPatients
FROM Doctor d
INNER JOIN Department dep ON dep.DepartmentID = d.DepartmentID
INNER JOIN Hospital h ON h.HospitalID = dep.HospitalID
LEFT JOIN Appointment a ON a.DoctorID = d.DoctorID
LEFT JOIN Consultation c ON c.AppointmentID = a.AppointmentID
GROUP BY d.DoctorID, d.FirstName, d.LastName, dep.SpecialityName, h.Name;

DELIMITER $$

DROP PROCEDURE IF EXISTS hospital_bed_capacity_report$$
CREATE PROCEDURE hospital_bed_capacity_report()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_hospital_id BIGINT UNSIGNED;
    DECLARE v_hospital_name VARCHAR(160);
    DECLARE v_total_beds INT;
    DECLARE v_free_beds INT;

    DECLARE hospital_cursor CURSOR FOR
        SELECT h.HospitalID,
               h.Name,
               COUNT(b.BedNumber) AS Total_Beds,
               COALESCE(SUM(CASE WHEN b.Status = 'Free' THEN 1 ELSE 0 END), 0) AS Free_Beds
        FROM Hospital h
        LEFT JOIN Bed b ON b.HospitalID = h.HospitalID
        GROUP BY h.HospitalID, h.Name
        ORDER BY h.HospitalID;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS temp_hospital_bed_report;
        RESIGNAL;
    END;

    DROP TEMPORARY TABLE IF EXISTS temp_hospital_bed_report;
    CREATE TEMPORARY TABLE temp_hospital_bed_report (
        HospitalID   BIGINT UNSIGNED,
        HospitalName VARCHAR(160),
        TotalBeds    INT,
        FreeBeds     INT,
        OccupiedBeds INT
    );

    OPEN hospital_cursor;

    hospital_loop: LOOP
        FETCH hospital_cursor
        INTO v_hospital_id, v_hospital_name, v_total_beds, v_free_beds;

        IF v_done = 1 THEN
            LEAVE hospital_loop;
        END IF;

        INSERT INTO temp_hospital_bed_report
        VALUES (v_hospital_id, v_hospital_name, v_total_beds,
                v_free_beds, v_total_beds - v_free_beds);
    END LOOP;

    CLOSE hospital_cursor;

    SELECT HospitalID, HospitalName, TotalBeds, FreeBeds, OccupiedBeds
    FROM temp_hospital_bed_report
    ORDER BY HospitalID;

    SELECT COUNT(*) AS HospitalsCovered,
           COALESCE(SUM(TotalBeds), 0) AS RegisteredBeds,
           COALESCE(SUM(FreeBeds), 0) AS TotalFreeBeds,
           COALESCE(SUM(OccupiedBeds), 0) AS TotalOccupiedBeds
    FROM temp_hospital_bed_report;

    DROP TEMPORARY TABLE IF EXISTS temp_hospital_bed_report;
END$$

DROP PROCEDURE IF EXISTS patient_sos_history_report$$
CREATE PROCEDURE patient_sos_history_report(IN p_patient_id BIGINT UNSIGNED)
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_sos_id BIGINT UNSIGNED;
    DECLARE v_hospital_id BIGINT UNSIGNED;
    DECLARE v_hospital_name VARCHAR(160);
    DECLARE v_reported_at DATETIME;
    DECLARE v_sos_status VARCHAR(20);
    DECLARE v_distance DECIMAL(8,2);
    DECLARE v_dispatch_id BIGINT UNSIGNED;
    DECLARE v_ambulance_number VARCHAR(30);
    DECLARE v_dispatch_time DATETIME;
    DECLARE v_released_at DATETIME;

    DECLARE sos_cursor CURSOR FOR
        SELECT s.SOSReportID, s.HospitalID, h.Name, s.ReportedAt,
               s.Status, s.DistanceAtDispatchKm, ad.DispatchID,
               a.RegistrationNumber, ad.DispatchTime, ad.ReleasedAt
        FROM SOSReport s
        INNER JOIN Hospital h ON h.HospitalID = s.HospitalID
        LEFT JOIN AmbulanceDispatch ad ON ad.SOSReportID = s.SOSReportID
        LEFT JOIN Ambulance a ON a.AmbulanceID = ad.AmbulanceID
        WHERE s.PatientID = p_patient_id
        ORDER BY s.ReportedAt, s.SOSReportID, ad.DispatchTime;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS temp_patient_sos_history;
        RESIGNAL;
    END;

    IF NOT EXISTS (SELECT 1 FROM Patient WHERE PatientID = p_patient_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Patient ID does not exist';
    END IF;

    DROP TEMPORARY TABLE IF EXISTS temp_patient_sos_history;
    CREATE TEMPORARY TABLE temp_patient_sos_history (
        SOSReportID           BIGINT UNSIGNED,
        HospitalID            BIGINT UNSIGNED,
        HospitalName          VARCHAR(160),
        ReportedAt            DATETIME,
        SOSStatus             VARCHAR(20),
        DistanceAtDispatchKm  DECIMAL(8,2),
        DispatchID            BIGINT UNSIGNED NULL,
        AmbulanceRegistration VARCHAR(30)     NULL,
        DispatchTime          DATETIME        NULL,
        ReleasedAt            DATETIME        NULL
    );

    OPEN sos_cursor;

    sos_loop: LOOP
        FETCH sos_cursor INTO v_sos_id, v_hospital_id, v_hospital_name,
            v_reported_at, v_sos_status, v_distance, v_dispatch_id,
            v_ambulance_number, v_dispatch_time, v_released_at;

        IF v_done = 1 THEN
            LEAVE sos_loop;
        END IF;

        INSERT INTO temp_patient_sos_history
        VALUES (v_sos_id, v_hospital_id, v_hospital_name, v_reported_at,
                v_sos_status, v_distance, v_dispatch_id, v_ambulance_number,
                v_dispatch_time, v_released_at);
    END LOOP;

    CLOSE sos_cursor;

    SELECT * FROM temp_patient_sos_history
    ORDER BY ReportedAt, SOSReportID, DispatchTime;

    SELECT COUNT(DISTINCT SOSReportID) AS TotalSOSReports,
           COUNT(DISTINCT CASE WHEN SOSStatus = 'Resolved' THEN SOSReportID END) AS ResolvedSOSReports,
           COUNT(DispatchID) AS DispatchHistoryRows
    FROM temp_patient_sos_history;

    DROP TEMPORARY TABLE IF EXISTS temp_patient_sos_history;
END$$

DROP FUNCTION IF EXISTS count_patient_completed_appointments$$
CREATE FUNCTION count_patient_completed_appointments(p_patient_id BIGINT UNSIGNED)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_total INT DEFAULT 0;

    SELECT COUNT(*)
    INTO v_total
    FROM Appointment
    WHERE PatientID = p_patient_id
      AND Status = 'Completed';

    RETURN v_total;
END$$

DROP FUNCTION IF EXISTS get_hospital_free_bed_count$$
CREATE FUNCTION get_hospital_free_bed_count(p_hospital_id BIGINT UNSIGNED)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_free_beds INT DEFAULT 0;

    SELECT COUNT(*)
    INTO v_free_beds
    FROM Bed
    WHERE HospitalID = p_hospital_id
      AND Status = 'Free';

    RETURN v_free_beds;
END$$

DROP PROCEDURE IF EXISTS patient_care_summary$$
CREATE PROCEDURE patient_care_summary(IN p_patient_id BIGINT UNSIGNED)
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM Patient WHERE PatientID = p_patient_id
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Patient ID does not exist';
    END IF;

    SELECT p.PatientID,
           CONCAT(p.FirstName, ' ', p.LastName) AS PatientName,
           p.DateOfBirth, p.Gender, p.Email, p.Address, p.BloodGroup,
           pc.ContactNumber
    FROM Patient p
    LEFT JOIN PatientContact pc ON pc.PatientID = p.PatientID
    WHERE p.PatientID = p_patient_id
    ORDER BY pc.ContactNumber;

    SELECT a.AppointmentID, a.AppointmentDate, a.TimeSlot, a.Mode,
           a.Status,
           CONCAT(d.FirstName, ' ', d.LastName) AS DoctorName,
           dep.SpecialityName, h.Name AS HospitalName
    FROM Appointment a
    INNER JOIN Doctor d ON d.DoctorID = a.DoctorID
    INNER JOIN Department dep ON dep.DepartmentID = d.DepartmentID
    INNER JOIN Hospital h ON h.HospitalID = dep.HospitalID
    WHERE a.PatientID = p_patient_id
    ORDER BY a.AppointmentDate DESC, a.TimeSlot DESC;

    SELECT c.ConsultationID, c.AppointmentID, c.ConsultationDate,
           c.Complaint, c.Diagnosis, c.AdviceNotes,
           pr.PrescriptionID, pr.DateIssued, pr.FollowUpDate,
           m.Name AS MedicineName, pi.Dosage, pi.Frequency, pi.Duration
    FROM Appointment a
    INNER JOIN Consultation c ON c.AppointmentID = a.AppointmentID
    LEFT JOIN Prescription pr ON pr.ConsultationID = c.ConsultationID
    LEFT JOIN PrescriptionItem pi ON pi.PrescriptionID = pr.PrescriptionID
    LEFT JOIN Medicine m ON m.MedicineID = pi.MedicineID
    WHERE a.PatientID = p_patient_id
    ORDER BY c.ConsultationDate DESC, pr.PrescriptionID, m.Name;

    SELECT s.SOSReportID, s.ReportedAt, s.Status,
           s.Latitude, s.Longitude, s.DistanceAtDispatchKm,
           h.Name AS RoutedHospital
    FROM SOSReport s
    INNER JOIN Hospital h ON h.HospitalID = s.HospitalID
    WHERE s.PatientID = p_patient_id
    ORDER BY s.ReportedAt DESC;
END$$

DROP PROCEDURE IF EXISTS register_sos_report$$
CREATE PROCEDURE register_sos_report(
    IN p_patient_id      BIGINT UNSIGNED,
    IN p_hospital_id     BIGINT UNSIGNED,
    IN p_reported_at     DATETIME,
    IN p_photo_reference VARCHAR(500),
    IN p_latitude        DECIMAL(9,6),
    IN p_longitude       DECIMAL(9,6),
    IN p_distance_km     DECIMAL(8,2)
)
BEGIN
    DECLARE v_new_sos_id BIGINT UNSIGNED;

    IF NOT EXISTS (SELECT 1 FROM Patient WHERE PatientID = p_patient_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invalid PatientID';
    END IF;

    IF NOT EXISTS (SELECT 1 FROM Hospital WHERE HospitalID = p_hospital_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invalid HospitalID';
    END IF;

    IF p_reported_at IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'ReportedAt is required';
    END IF;

    IF p_latitude IS NULL OR p_latitude < -90 OR p_latitude > 90 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Latitude must be between -90 and 90';
    END IF;

    IF p_longitude IS NULL OR p_longitude < -180 OR p_longitude > 180 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Longitude must be between -180 and 180';
    END IF;

    IF p_distance_km IS NULL OR p_distance_km < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Distance must be zero or greater';
    END IF;

    INSERT INTO SOSReport
        (PatientID, HospitalID, ReportedAt, PhotoReference,
         Latitude, Longitude, Status, DistanceAtDispatchKm)
    VALUES
        (p_patient_id, p_hospital_id, p_reported_at, p_photo_reference,
         p_latitude, p_longitude, 'Reported', p_distance_km);

    SET v_new_sos_id = LAST_INSERT_ID();

    SELECT v_new_sos_id AS NewSOSReportID,
           'SOS report registered successfully' AS Message;
END$$

DROP TRIGGER IF EXISTS validate_sos_status_insert$$
CREATE TRIGGER validate_sos_status_insert
BEFORE INSERT ON SOSReport
FOR EACH ROW
BEGIN
    IF NEW.Status IS NULL OR NEW.Status <> 'Reported' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'A new SOS report must begin with Reported status';
    END IF;
END$$

DROP TRIGGER IF EXISTS validate_sos_status_update$$
CREATE TRIGGER validate_sos_status_update
BEFORE UPDATE ON SOSReport
FOR EACH ROW
BEGIN
    IF NOT (
        NEW.Status = OLD.Status
        OR (OLD.Status = 'Reported' AND NEW.Status = 'Dispatched')
        OR (OLD.Status = 'Dispatched' AND NEW.Status = 'Resolved')
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invalid SOS status transition; allowed path is Reported to Dispatched to Resolved';
    END IF;
END$$

DROP TRIGGER IF EXISTS validate_active_dispatch_insert$$
CREATE TRIGGER validate_active_dispatch_insert
BEFORE INSERT ON AmbulanceDispatch
FOR EACH ROW
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM Ambulance a
        INNER JOIN SOSReport s ON s.HospitalID = a.HospitalID
        WHERE a.AmbulanceID = NEW.AmbulanceID
          AND s.SOSReportID = NEW.SOSReportID
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Ambulance must belong to the hospital routed for this SOS report';
    END IF;

    IF NEW.ReleasedAt IS NULL AND EXISTS (
        SELECT 1
        FROM AmbulanceDispatch ad
        WHERE ad.ReleasedAt IS NULL
          AND (ad.AmbulanceID = NEW.AmbulanceID
               OR ad.SOSReportID = NEW.SOSReportID)
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Ambulance or SOS report already has an active dispatch';
    END IF;
END$$

DROP TRIGGER IF EXISTS validate_active_dispatch_update$$
CREATE TRIGGER validate_active_dispatch_update
BEFORE UPDATE ON AmbulanceDispatch
FOR EACH ROW
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM Ambulance a
        INNER JOIN SOSReport s ON s.HospitalID = a.HospitalID
        WHERE a.AmbulanceID = NEW.AmbulanceID
          AND s.SOSReportID = NEW.SOSReportID
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Ambulance must belong to the hospital routed for this SOS report';
    END IF;

    IF NEW.ReleasedAt IS NULL AND EXISTS (
        SELECT 1
        FROM AmbulanceDispatch ad
        WHERE ad.ReleasedAt IS NULL
          AND ad.DispatchID <> NEW.DispatchID
          AND (ad.AmbulanceID = NEW.AmbulanceID
               OR ad.SOSReportID = NEW.SOSReportID)
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Ambulance or SOS report already has an active dispatch';
    END IF;
END$$

DELIMITER ;

INSERT INTO Patient (PatientID, FirstName, LastName, DateOfBirth, Gender, Email, Address, BloodGroup) VALUES
    (1, 'Aarav', 'Sharma', '1994-05-14', 'Male',   'aarav.sharma@example.com', 'Sector 17, Chandigarh', 'O+'),
    (2, 'Meera', 'Nair',   '1988-11-22', 'Female', 'meera.nair@example.com',   'Phase 7, Mohali',       'A+'),
    (3, 'Rohan', 'Verma',  '2001-03-09', 'Male',   'rohan.verma@example.com',  'Sector 11, Panchkula',  'B+');

INSERT INTO PatientContact (PatientID, ContactNumber) VALUES
    (1, '+91-9876501111'),
    (1, '+91-9876501112'),
    (2, '+91-9876502222'),
    (3, '+91-9876503333');

INSERT INTO Hospital (HospitalID, Name, Street, City, State, Pincode, Is24x7Emergency) VALUES
    (1, 'CareBridge City Care Hospital',   '12 Madhya Marg',   'Chandigarh', 'Chandigarh', '160017', TRUE),
    (2, 'Lifeline Trauma & Ortho Center',  '45 Sector 62',     'Mohali',     'Punjab',     '160062', TRUE),
    (3, 'Sunrise Multi-Speciality Clinic', '88 Sector 12',     'Panchkula',  'Haryana',    '134112', FALSE);

INSERT INTO Department (DepartmentID, HospitalID, SpecialityName, Description) VALUES
    (1, 1, 'Cardiology',         'Cardiac consultation and diagnostics'),
    (2, 1, 'Emergency & Trauma', '24x7 acute emergency response unit'),
    (3, 2, 'Orthopedics',        'Bone, joint and sports injury care'),
    (4, 2, 'General Medicine',   'Primary care and internal medicine'),
    (5, 3, 'Pediatrics',         'Child and adolescent healthcare');

INSERT INTO Doctor (DoctorID, FirstName, LastName, YearsOfExperience, ConsultationFee, DepartmentID) VALUES
    (1, 'Kavita',    'Rao',   12, 800.00, 1),
    (2, 'Vikram',    'Mehta',  9, 700.00, 3),
    (3, 'Ananya',    'Iyer',   6, 500.00, 4),
    (4, 'Siddharth', 'Bose',  10, 650.00, 5);

INSERT INTO DoctorQualification (DoctorID, Qualification) VALUES
    (1, 'MBBS'),
    (1, 'DM Cardiology'),
    (2, 'MBBS'),
    (2, 'MS Orthopedics'),
    (3, 'MBBS'),
    (3, 'MD General Medicine'),
    (4, 'MBBS'),
    (4, 'MD Pediatrics');

INSERT INTO Bed (HospitalID, BedNumber, WardType, Status) VALUES
    (1, 'ICU-101', 'ICU',       'Occupied'),
    (1, 'ICU-102', 'ICU',       'Free'),
    (1, 'GEN-201', 'General',   'Free'),
    (1, 'GEN-202', 'General',   'Occupied'),
    (2, 'TRM-01',  'Trauma',    'Occupied'),
    (2, 'TRM-02',  'Trauma',    'Occupied'),
    (2, 'GEN-101', 'General',   'Free'),
    (3, 'PED-01',  'Pediatric', 'Free'),
    (3, 'PED-02',  'Pediatric', 'Free');

INSERT INTO Appointment (AppointmentID, PatientID, DoctorID, AppointmentDate, TimeSlot, Mode, Status) VALUES
    (1, 1, 1, '2026-12-05', '10:00:00', 'Video Consult', 'Completed'),
    (2, 1, 2, '2026-12-10', '11:30:00', 'In-person',     'Completed'),
    (3, 1, 1, CURDATE(),    '17:00:00', 'Chat Consult',  'Scheduled'),
    (4, 2, 3, '2026-12-12', '09:30:00', 'In-person',     'Completed'),
    (5, 2, 1, CURDATE(),    '18:00:00', 'Video Consult', 'Scheduled'),
    (6, 3, 4, '2026-12-14', '15:00:00', 'Video Consult', 'Cancelled'),
    (7, 3, 2, '2026-12-15', '16:00:00', 'In-person',     'No-show');

INSERT INTO Consultation (ConsultationID, AppointmentID, ConsultationDate, Complaint, Diagnosis, AdviceNotes, Mode) VALUES
    (1, 1, '2026-12-05 10:15:00',
        'Mild chest tightness after climbing stairs',
        'Borderline hypertension',
        'Reduce sodium intake and maintain daily BP log',
        'Video Consult'),
    (2, 2, '2026-12-10 11:45:00',
        'Right knee stiffness after jogging',
        'Mild patellar tendinitis',
        'Physiotherapy and rest for 2 weeks; no medication required',
        'In-person'),
    (3, 4, '2026-12-12 09:45:00',
        'Persistent fever and dry cough for 3 days',
        'Acute viral upper respiratory infection',
        'Adequate hydration and 6-hourly temperature monitoring',
        'In-person');

INSERT INTO Medicine (MedicineID, Name, Composition, Manufacturer) VALUES
    (1, 'Amlopress 5',    'Amlodipine 5mg',                                         'Cipla'),
    (2, 'Ecosprin 75',    'Aspirin 75mg',                                           'USV'),
    (3, 'Dolo 650',       'Paracetamol 650mg',                                      'Micro Labs'),
    (4, 'Ascoril D Plus', 'Dextromethorphan + Phenylephrine + Chlorpheniramine',    'Glenmark');

INSERT INTO Prescription (PrescriptionID, ConsultationID, DateIssued, FollowUpDate) VALUES
    (1, 1, '2026-12-05', '2027-01-05'),
    (2, 3, '2026-12-12', '2026-12-19');

INSERT INTO PrescriptionItem (PrescriptionID, MedicineID, Dosage, Frequency, Duration) VALUES
    (1, 1, '1 tablet', 'Once daily (morning)',               '30 days'),
    (1, 2, '1 tablet', 'Once daily (after lunch)',           '30 days'),
    (2, 3, '1 tablet', 'SOS if fever > 100 F (max 3x/day)',  '5 days'),
    (2, 4, '10 ml',    'Twice daily after meals',            '5 days');

INSERT INTO Ambulance (AmbulanceID, HospitalID, RegistrationNumber, DriverName, CurrentAvailability) VALUES
    (1, 1, 'CH-01-AMB-101', 'Rajesh Kumar',  TRUE),
    (2, 1, 'CH-01-AMB-102', 'Suresh Yadav',  FALSE),
    (3, 2, 'PB-65-AMB-201', 'Harpreet Singh', TRUE);

INSERT INTO SOSReport (SOSReportID, PatientID, HospitalID, ReportedAt, PhotoReference, Latitude, Longitude, Status, DistanceAtDispatchKm) VALUES
    (1, 1, 1, '2026-12-01 09:10:00', 's3://carebridge-sos/sos_001.jpg', 30.704600, 76.717900, 'Reported', 3.50),
    (2, 1, 1, '2026-12-16 09:55:00', NULL,                              30.712000, 76.725000, 'Reported', 4.10),
    (3, 2, 2, '2026-12-16 10:15:00', NULL,                              30.733300, 76.779400, 'Reported', 2.80),
    (4, 3, 1, '2026-12-10 14:05:00', 's3://carebridge-sos/sos_004.jpg', 30.695000, 76.710000, 'Reported', 5.20);

UPDATE SOSReport SET Status = 'Dispatched' WHERE SOSReportID = 1;
INSERT INTO AmbulanceDispatch (DispatchID, AmbulanceID, SOSReportID, DispatchTime, ReleasedAt)
VALUES (1, 1, 1, '2026-12-01 09:15:00', '2026-12-01 09:50:00');
UPDATE SOSReport SET Status = 'Resolved' WHERE SOSReportID = 1;

UPDATE SOSReport SET Status = 'Dispatched' WHERE SOSReportID = 4;
INSERT INTO AmbulanceDispatch (DispatchID, AmbulanceID, SOSReportID, DispatchTime, ReleasedAt)
VALUES (2, 1, 4, '2026-12-10 14:10:00', '2026-12-10 14:45:00');
UPDATE SOSReport SET Status = 'Resolved' WHERE SOSReportID = 4;

UPDATE SOSReport SET Status = 'Dispatched' WHERE SOSReportID = 2;
INSERT INTO AmbulanceDispatch (DispatchID, AmbulanceID, SOSReportID, DispatchTime, ReleasedAt)
VALUES (3, 2, 2, '2026-12-16 10:00:00', NULL);

SHOW TABLES;

SELECT 'Patient' AS TableName, COUNT(*) AS RowCount FROM Patient
UNION ALL SELECT 'Appointment',       COUNT(*) FROM Appointment
UNION ALL SELECT 'Consultation',      COUNT(*) FROM Consultation
UNION ALL SELECT 'Prescription',      COUNT(*) FROM Prescription
UNION ALL SELECT 'SOSReport',         COUNT(*) FROM SOSReport
UNION ALL SELECT 'AmbulanceDispatch', COUNT(*) FROM AmbulanceDispatch;

SELECT Email, COUNT(*) AS DuplicateCount
FROM Patient
GROUP BY Email
HAVING COUNT(*) > 1;

SELECT HospitalID, SpecialityName, COUNT(*) AS DuplicateCount
FROM Department
GROUP BY HospitalID, SpecialityName
HAVING COUNT(*) > 1;

SELECT AmbulanceID, COUNT(*) AS ActiveDispatches
FROM AmbulanceDispatch
WHERE ReleasedAt IS NULL
GROUP BY AmbulanceID
HAVING COUNT(*) > 1;

SELECT SOSReportID, COUNT(*) AS ActiveDispatches
FROM AmbulanceDispatch
WHERE ReleasedAt IS NULL
GROUP BY SOSReportID
HAVING COUNT(*) > 1;

SELECT p.PatientID, p.FirstName, p.LastName,
       a.AppointmentID, a.AppointmentDate, a.TimeSlot, a.Status,
       d.DoctorID, d.FirstName AS DoctorFirstName, d.LastName AS DoctorLastName
FROM Patient p
JOIN Appointment a ON a.PatientID = p.PatientID
JOIN Doctor d ON d.DoctorID = a.DoctorID;

SELECT d.DoctorID, d.FirstName, d.LastName,
       dep.SpecialityName, h.Name AS HospitalName
FROM Doctor d
JOIN Department dep ON dep.DepartmentID = d.DepartmentID
JOIN Hospital h ON h.HospitalID = dep.HospitalID;

SELECT a.AppointmentID, a.Status, c.ConsultationID,
       c.ConsultationDate, c.Diagnosis
FROM Appointment a
LEFT JOIN Consultation c ON c.AppointmentID = a.AppointmentID;

SELECT c.ConsultationID, pr.PrescriptionID,
       m.MedicineID, m.Name, pi.Dosage, pi.Frequency, pi.Duration
FROM Consultation c
LEFT JOIN Prescription pr ON pr.ConsultationID = c.ConsultationID
LEFT JOIN PrescriptionItem pi ON pi.PrescriptionID = pr.PrescriptionID
LEFT JOIN Medicine m ON m.MedicineID = pi.MedicineID;

SELECT h.HospitalID, h.Name,
       COUNT(b.BedNumber) AS TotalBedCapacity,
       COALESCE(SUM(CASE WHEN b.Status = 'Free' THEN 1 ELSE 0 END), 0) AS TotalAvailableBeds
FROM Hospital h
LEFT JOIN Bed b ON b.HospitalID = h.HospitalID
GROUP BY h.HospitalID, h.Name;

SELECT s.SOSReportID, s.ReportedAt, s.Status,
       p.PatientID, p.FirstName, p.LastName,
       h.HospitalID, h.Name AS RoutedHospital,
       ad.DispatchID, ad.DispatchTime, ad.ReleasedAt,
       am.RegistrationNumber
FROM SOSReport s
JOIN Patient p ON p.PatientID = s.PatientID
JOIN Hospital h ON h.HospitalID = s.HospitalID
LEFT JOIN AmbulanceDispatch ad ON ad.SOSReportID = s.SOSReportID
LEFT JOIN Ambulance am ON am.AmbulanceID = ad.AmbulanceID;

SELECT * FROM vw_hospital_bed_availability;
SELECT * FROM vw_doctor_workload_summary;

SHOW PROCEDURE STATUS WHERE Db = DATABASE();
SHOW FUNCTION STATUS  WHERE Db = DATABASE();
SHOW TRIGGERS;

CALL hospital_bed_capacity_report();
CALL patient_sos_history_report(1);

SELECT count_patient_completed_appointments(1) AS CompletedAppointments;
SELECT get_hospital_free_bed_count(1) AS AvailableBeds;

CALL patient_care_summary(1);
CALL register_sos_report(1, 1, NOW(), NULL, 30.704600, 76.717900, 4.25);
