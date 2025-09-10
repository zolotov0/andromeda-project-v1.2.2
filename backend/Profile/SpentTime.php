<?php
    $data = $_GET['data'] ?? "not found";
    if ($data != "not found") {
        require_once('../Features.php');
        try {
            $decryptedText = $featuresClass->decryptText($data,  $featuresClass->key,  $featuresClass->iv);
            $data = json_decode($decryptedText, true);
            if ($data === null && json_last_error() !== JSON_ERROR_NONE) {
                exit(404);
            }
            require_once('../../Database/database_access.php');
            $sql = "SELECT * FROM Script WHERE ID = '".$data['ID']."'";
            $result = mysqli_query($db, $sql);
            if (mysqli_num_rows($result) != 0) {
                $user = mysqli_fetch_assoc($result);
                $sql = "UPDATE Script SET OnlineTime = OnlineTime + '".$data['SPENT']."' WHERE ID = '".$data['ID']."'";
                mysqli_query($db, $sql);
                mysqli_close($db);
            }
        } catch (Exception $e) {
            
            exit(404);
        }
    }
?>


