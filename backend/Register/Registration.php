<?php

    $data = $_GET['data'] ?? "not found";

    function isAllowedCharacters($str) {
        $pattern = '/^[a-zA-Z0-9_]+$/u';
        return preg_match($pattern, $str) === 1;
    }

    if ($data != "not found") {
        require_once('../Features.php');
        try {
            $decryptedText = $featuresClass->decryptText($data,  $featuresClass->key,  $featuresClass->iv);

            $data = json_decode($decryptedText, true);
            if ($data === null && json_last_error() !== JSON_ERROR_NONE) {
                exit(404);
            }
        
            if (!isAllowedCharacters($data['NICK']) || strlen($data['NICK']) > 32 || strlen($data['NICK']) < 3) {
                echo "Error";
                exit();
            }

            
            $fileManager = fopen("../Log/log Reg.txt", 'a');
            fwrite($fileManager, "\nNICK: ".$data['NICK']." ID: ".$data['ID']." DEVICE: ".$data['DEVICE']." VERSION: ".$data['VERSION']." TIME: ".date("d.m.Y")." at ".date("H:i:s")." IP: ".$_SERVER['HTTP_CF_CONNECTING_IP']);
            fclose($fileManager);
            
            require_once('../../Database/database_access.php');

            $api = $featuresClass->generateRandomString(32);
            $reg = date('d.m.Y')." at ".date('H:i');
            $currentDateTime = new DateTime();
            $currentDateTime->modify('-1 day');
            $formattedDateTime = $currentDateTime->format('d.m.Y H:i:s');
            $IP_Country = $_SERVER['HTTP_CF_CONNECTING_IP']." (".$_SERVER['HTTP_CF_IPCOUNTRY'].")";
            $sql = "INSERT INTO Script (ID, Balance, Nick, Avatar, Local, NumStart, OnlineTime, RefCount, RefBalance, RefFrom, Device, Api, TgID, BonusTime, TimeReg, VerReg, IP) 
        VALUES ('" . $data["ID"] . "', '0', '" . $data["NICK"] . "', '❔', '" . $data["LOCAL"] . "', '1', '0', '0', '0', '" . $data["REF"] . "', '" . $data["DEVICE"] . "', '{$api}', '0', '{$formattedDateTime}', '{$reg}', '" . $data["VERSION"] . "', '{$IP_Country}')";
            mysqli_query($db, $sql);
            $sql = 'UPDATE Script SET RefCount = RefCount + 1 WHERE ID = "'.$data["REF"].'"';
            mysqli_query($db, $sql);
            mysqli_close($db);
            echo "Success";
            exit();
        } catch (Exception $e) {
            exit(404);
        }
    }

?>