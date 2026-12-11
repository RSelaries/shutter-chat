# shutter-chat
Un jeu narratif qui traite du sujet des rixes.


## Documentation

Les discussions sont gérées par le plugin [Dialogue Manager](https://dialogue.nathanhoad.net/).

### Somaire

1. [Conversations (*Autoloads*)](#conversations-autoload)
2. [Characters (*Class*)](#characters-class)
3. [DialogueResource (*Resource*)](#dialogueresource-resource)

### Conversations (*Autoload*)


Les données des discussions sont gérées par l'autoload `Conversations` (*res://dialogue_data/conversations.gd*) qui contient:

- Une **constante** qui représente la *key* d'une des conversations
<br>*ex:* `const START_CONVERSATION = &"start_conversation"`

- Un **tableau** *"conversations"* qui contient le groupe et la resource de chaque conversation.
<br>*ex:*

```gdscript
var conversations: Dictionnary[StringName, Dictionnary] = {
    START_CONVERSATION {
        "group": groups.ami_1,
        "resource": preload("uid://bkr51cajdsf6r"),
    }
}
```

- Un **tableau** qui contient les informations des groupes (les discussions ouvertes)
<br>*ex:*
```gdscript
var groups = {
    "ami_1": {
        "name": "Ami 1",
        "icon": Characters.JOHN_PORK_PFP,
        "unread": 0, "log": [], "node": null
    },
}
```


### Characters (*Class*)

La classe `Characters` (*res://dialogue_data/characters.gd*) contient les informations suivantes sur les différents personnages du jeu:

- Les différentes photos de profil
<br>*ex:* `const DEFAULT_PFP = preload("uid://dfe02qgf7gydp")`

- Un **tableau** pour chaque personnage qui contient son nom et sa photo de profil
<br>*ex:*
```gdscript
const PLAYER = {
    "display_name": "Toi",
    "pfp": DEFAULT_PFP
}
```

- Un **tableau** qui contient les infos de **tous** les personnages
<br>*ex:*
```gdscript
const characters_list: Dictionary[StringName, Dictionary] = {
    "player": PLAYER,
    "ami_1": AMI_1,
    "ennemi_1": ENNEMI_1,
}
```

### DialogueResource (*Resource*)

Les différentes conversations sont stockées sous la forma d'une resource `DialogueResource` (les resource du plugin [Dialogue Manager](https://dialogue.nathanhoad.net/)).

Elles se situent dans le dossier *"res://dialogue_data/"*.

Les conversations s'écrivent comme des *dialogue* normaux de **Dialogue Manager** avec quelques particularités:

- Le nom du personnage doit être un des noms définits dans le tableau `Characters.characters_list`
<br>*ex:* `ami_1: Salut !`

- Le **BBCode** `[wait=N]` et `[speed=N]` n'as aucun effet

- Les tags customs sont utilisés:

    - `[#action]` : modifie le style de la réponse pour montrer que c'est une action est pas un message

    - `[#icon=icon_name]` : modifie l'îcone affichée à côté de la réponse

- Les [fonctions](https://dialogue.nathanhoad.net/v4.x/conditions-and-mutations#mutations) suivantes sont disponibles:
    
    - `start_conv(conv_name: StringName, cue: String)` : pour lancer une conversation à un certain [titre](https://dialogue.nathanhoad.net/v4.x/writing-dialogue#cues-and-jumps)

    -    `add_status(status: String, notif: bool = true)` : Qui permet d'ajouter un message d'information dans une conversations
    <br>*ex:* `add_status("%s a ajouté Karim67 au groupe." % Character.ENNEMI_1.display_name)`

    - `get_player_name()` : renvoi le nom du joueur
    <br>*ex:* `ami_1: Salut {{get_player_name()}} !`