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
                $sql = "UPDATE Script SET NumStart = NumStart + 1 WHERE ID = '".$data['ID']."'";
                mysqli_query($db, $sql);
                echo $featuresClass->encryptText('{"NICK":"'.$user["Nick"].'", "REGISTER":"NO", "TOKEN":"'.$data['TOKEN'].'", "LOCAL":"'.$user["Local"].'", "AVATAR":"'.$user["Avatar"].'", "BALANCE":"'.$user["Balance"].'"}',  $featuresClass->key,  $featuresClass->iv);
            } else {
                echo $featuresClass->encryptText('{"REGISTER":"YES", "TOKEN":"'.$data['TOKEN'].'", "LOCAL":"'.$data["LOCAL"].'", "AVATAR":"❔", "BALANCE":"0"}',  $featuresClass->key,  $featuresClass->iv);
            }
        } catch (Exception $e) {
            
            exit(404);
        }
    }
?>


