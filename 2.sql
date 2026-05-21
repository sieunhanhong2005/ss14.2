USE ClinicDB;
/*
	Theo nhu ACID 2 thao tac giai phong giuong cu va gan giuong moi phai thanh cong cung luc hoac loi cung nhau
*/
DELIMITER //

CREATE PROCEDURE TransferBed(IN p_patient_id INT, IN p_new_bed_id INT)
BEGIN
    UPDATE Beds SET patient_id = NULL WHERE patient_id = p_patient_id;
    
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Sự cố: Máy chủ bị treo ngắt kết nối giữa chừng!';
    
    UPDATE Beds SET patient_id = p_patient_id WHERE bed_id = p_new_bed_id;
END //

DELIMITER ;

CALL TransferBed(1, 201);
SELECT * FROM Beds;

UPDATE Beds SET patient_id = 1 WHERE bed_id = 101;
UPDATE Beds SET patient_id = NULL WHERE bed_id = 201;

DROP PROCEDURE IF EXISTS TransferBed;

DELIMITER //

CREATE PROCEDURE TransferBed(IN p_patient_id INT, IN p_new_bed_id INT)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    UPDATE Beds 
    SET patient_id = NULL 
    WHERE patient_id = p_patient_id;
    
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Sự cố: Máy chủ bị treo ngắt kết nối giữa chừng!';
    
    UPDATE Beds 
    SET patient_id = p_patient_id 
    WHERE bed_id = p_new_bed_id;

    COMMIT;
END //

DELIMITER ;
