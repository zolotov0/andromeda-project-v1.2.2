<?php

    function secondsToHours($seconds) {
        $hours = floor($seconds / 3600);
        $minutes = floor(($seconds % 3600) / 60);
        $decimalHours = $hours + ($minutes / 60);
        return number_format($decimalHours, 2);
    }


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

                $sql = "SELECT
                (SELECT COUNT(*) FROM Script WHERE Balance >= (SELECT Balance FROM Script WHERE ID = '".$data['ID']."')) AS BalanceRating,
                (SELECT COUNT(*) FROM Script WHERE NumStart >= (SELECT NumStart FROM Script WHERE ID = '".$data['ID']."')) AS NumStartRating,
                (SELECT COUNT(*) FROM Script WHERE OnlineTime >= (SELECT OnlineTime FROM Script WHERE ID = '".$data['ID']."')) AS OnlineTimeRating,
                (SELECT COUNT(*) FROM Script) AS TotalElements";

                $result = mysqli_query($db, $sql);
                $row = mysqli_fetch_assoc($result);

                $BalanceRating = $row["BalanceRating"];
                $NumStartRating = $row["NumStartRating"];
                $OnlineTimeRating = $row["OnlineTimeRating"];
                $TotalElements = $row["TotalElements"];
                
                $sql = "SELECT Nick, Avatar, ID, Balance
                FROM Script
                ORDER BY Balance DESC
                LIMIT 5";

                $result = mysqli_query($db, $sql);

                $rating_data = array();
                $position = 1;

                while ($row = $result->fetch_assoc()) {
                    $avatar = $row["Avatar"];
                    $nickname = $row["Nick"];
                    $user_id = $row["ID"];
                    $balance = $row["Balance"];
                    $user_info = array(
                        "AVATAR" => $avatar,
                        "NICK" => $nickname,
                        "ID" => $user_id,
                        "BALANCE" => $balance
                    );
                    $rating_data[$position] = $user_info;

                    $position++;
                }
                $json_string = json_encode(array("RATING" => $rating_data), JSON_PRETTY_PRINT);



                echo $featuresClass->encryptText(
                    '{
                        "EXTRA":' . $json_string . ',
                        "TOTALREG":"' . $TotalElements . '",
                        "ONLINETIMERATING":"' . $OnlineTimeRating . '", 
                        "NUMSTARTRATING":"' . $NumStartRating . '", 
                        "BALANCERATING":"' . $BalanceRating . '", 
                        "TOKEN":"' . $data['TOKEN'] . '", 
                        "ID":"' . $data['ID'] . '",
                        "LOCAL":"' . $user["Local"] . '",
                        "AVATAR":"' . $user["Avatar"] . '",
                        "NICK":"' . $user["Nick"] . '",
                        "NUMSTART":"' . $user["NumStart"] . '",
                        "ONLINETIME":"' . secondsToHours($user["OnlineTime"]) . '",
                        "REFCOUNT":"' . $user["RefCount"] . '",
                        "REFBALANCE":"' . $user["RefBalance"] . '",
                        "REFFROM":"' . $user["RefFrom"] . '",
                        "API":"' . $user["Api"] . '",
                        "TGID":"' . $user["TgID"] . '",
                        "TIMEREG":"' . $user["TimeReg"] . '",
                        "BALANCE":"' . $user["Balance"] . '"
                    }',
                    $featuresClass->key,
                    $featuresClass->iv
                );
                mysqli_close($db);
            } else {
                echo "Error";
            }
        } catch (Exception $e) {
            
            exit(404);
        }
    }
?>


