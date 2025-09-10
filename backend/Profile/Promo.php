<?php
    $data = $_GET['data'] ?? "not found";
    if ($data != "not found") {
        require_once('../Features.php');
        $jsonPromo = json_decode(file_get_contents('promo_list.json'), true);

        try {
            $decryptedText = $featuresClass->decryptText($data, $featuresClass->key, $featuresClass->iv);
            $data = json_decode($decryptedText, true);

            if ($data === null && json_last_error() !== JSON_ERROR_NONE) {
                http_response_code(404);
                exit("Invalid data");
            }

            if (isset($jsonPromo[$data['PROMO']])) {
                if ($jsonPromo[$data['PROMO']]['ACTIVATION'] > 0 && !in_array($data['ID'], $jsonPromo[$data['PROMO']]['USER'])) {
                    $jsonPromo[$data['PROMO']]['ACTIVATION']--;
                    $jsonPromo[$data['PROMO']]['USER'][] = $data['ID'];
                    file_put_contents('promo_list.json', json_encode($jsonPromo, JSON_PRETTY_PRINT));
                    require_once('../../Database/database_access.php');
                    $sql = "SELECT * FROM Script WHERE ID = '" . mysqli_real_escape_string($db, $data['ID']) . "'";
                    $result = mysqli_query($db, $sql);

                    if ($result && mysqli_num_rows($result) != 0) {
                        $user = mysqli_fetch_assoc($result);
                        $sql = "UPDATE Script SET Balance = Balance + '" . mysqli_real_escape_string($db, $jsonPromo[$data['PROMO']]['VALUE']) . "' WHERE ID = '" . mysqli_real_escape_string($db, $data['ID']) . "'";
                        mysqli_query($db, $sql);
                        mysqli_close($db);
                        echo 'YES';
                    } else {
                        exit("User not found");
                    }
                } else {
                    exit("NOT AVAILABLE");
                }
            } else {
                exit("NOT FOUND");
            }
        } catch (Exception $e) {
            exit("An error occurred");
        }
    }
?>
