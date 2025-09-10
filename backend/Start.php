<?php

    $ver = $_GET['ver'] ?? "not found";
    $allow_version = [
        "v1.0.0", "v1.0.1", "v1.0.2", "v1.2.2 [ALPHA TEST]"
        ];

    if ($ver != "not found") {
        try {
            if (in_array($ver, $allow_version)) {
                header("Location: File/".$ver.".lua");
            } else {
                header("Location: File/version_error.lua");
            }
        } catch (Exception $e) {
            exit(404);
        }
    }

?>
