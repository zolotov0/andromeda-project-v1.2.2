<?php

    $data = <<<EOT

emojiBase = {
    {
        ["❔"] = {
            ["INSTALLED"] = false,
            ["RARITY"] = "UNCOMMON",
            ["REQUIREMENT"] = {
                ["Inputs"] = 0
            }
        }
    },

    {
        ["🐸"] = {
            ["INSTALLED"] = false,
            ["RARITY"] = "UNCOMMON",
            ["REQUIREMENT"] = {
                ["Inputs"] = 16
            }
        }
    },

    {
        ["😃"] = {
            ["INSTALLED"] = false,
            ["RARITY"] = "UNCOMMON",
            ["REQUIREMENT"] = {
                ["Inputs"] = 29
            }
        }
    },

    {
        ["😎"] = {
            ["INSTALLED"] = false,
            ["RARITY"] = "UNCOMMON",
            ["REQUIREMENT"] = {
                ["Inputs"] = 49
            }
        }
    },

    {
        ["🐱"] = {
            ["INSTALLED"] = false,
            ["RARITY"] = "COMMON",
            ["REQUIREMENT"] = {
                ["Inputs"] = 79
            }
        }
    },

    {
        ["🐶"] = {
            ["INSTALLED"] = false,
            ["RARITY"] = "COMMON",
            ["REQUIREMENT"] = {
                ["Inputs"] = 99
            }
        }
    },

    {
        ["🦊"] = {
            ["INSTALLED"] = false,
            ["RARITY"] = "COMMON",
            ["REQUIREMENT"] = {
                ["Inputs"] = 139
            }
        }
    },

    {
        ["🐻"] = {
            ["INSTALLED"] = false,
            ["RARITY"] = "COMMON",
            ["REQUIREMENT"] = {
                ["Hours Online"] = 8
            }
        }
    },

    {
        ["🐯"] = {
            ["INSTALLED"] = false,
            ["RARITY"] = "COMMON",
            ["REQUIREMENT"] = {
                ["Hours Online"] = 10
            }
        }
    },

    {
        ["👻"] = {
            ["INSTALLED"] = false,
            ["RARITY"] = "COMMON",
            ["REQUIREMENT"] = {
                ["Hours Online"] = 12
            }
        }
    },

    {
        ["🤠"] = {
            ["INSTALLED"] = false,
            ["RARITY"] = "RARE",
            ["REQUIREMENT"] = {
                ["Inputs"] = 219,
                ["Hours Online"] = 22
            }
        }
    },

    {
        ["🎅"] = {
            ["INSTALLED"] = false,
            ["RARITY"] = "RARE",
            ["REQUIREMENT"] = {
                ["Inputs"] = 279,
                ["Hours Online"] = 32
            }
        }
    },

    {
        ["🎃"] = {
            ["INSTALLED"] = false,
            ["RARITY"] = "RARE",
            ["REQUIREMENT"] = {
                ["Inputs"] = 439,
                ["Hours Online"] = 48
            }
        }
    },

    {
        ["👺"] = {
            ["INSTALLED"] = false,
            ["RARITY"] = "RARE",
            ["REQUIREMENT"] = {
                ["Inputs"] = 699,
                ["Hours Online"] = 62
            }
        }
    },

    {
        ["🎉"] = {
            ["INSTALLED"] = false,
            ["RARITY"] = "LEGENDARY",
            ["REQUIREMENT"] = {
                ["Inputs"] = 899,
                ["Hours Online"] = 78,
                ["Balance"] = 22
            }
        }
    },

    {
        ["🍺"] = {
            ["INSTALLED"] = false,
            ["RARITY"] = "LEGENDARY",
            ["REQUIREMENT"] = {
                ["Inputs"] = 1299,
                ["Hours Online"] = 129,
                ["Balance"] = 20
            }
        }
    },
    {
        ["😈"] = {
            ["INSTALLED"] = false,
            ["RARITY"] = "SPECIAL",
            ["REQUIREMENT"] = {
                ["Balance"] = 39
            }
        }
    },
    {
        ["🔮"] = {
            ["INSTALLED"] = false,
            ["RARITY"] = "SPECIAL",
            ["REQUIREMENT"] = {
                ["Balance"] = 56
            }
        }
    },

    {
        ["⚜️"] = {
            ["INSTALLED"] = false,
            ["RARITY"] = "SPECIAL",
            ["REQUIREMENT"] = {
                ["Balance"] = 99
            }
        }
    },

    {
        ["🐥"] = {
            ["INSTALLED"] = false,
            ["RARITY"] = "SPECIAL",
            ["REQUIREMENT"] = {
                ["Balance"] = 146
            }
        }
    },

    {
        ["🗿"] = {
            ["INSTALLED"] = false,
            ["RARITY"] = "MYTHICAL",
            ["REQUIREMENT"] = {
                ["Inputs"] = 2299,
                ["Hours Online"] = 199,
                ["Balance"] = 189
            }
        }
    },

    {
        ["👑"] = {
            ["INSTALLED"] = false,
            ["RARITY"] = "MYTHICAL",
            ["REQUIREMENT"] = {
                ["Inputs"] = 2999,
                ["Hours Online"] = 229,
                ["Balance"] = 249
            }
        }
    }
}

EOT;

    require_once('../Features.php');
    $avatarList = $featuresClass->encryptText($data,  $featuresClass->key,  $featuresClass->iv);
    echo $avatarList;
?>


