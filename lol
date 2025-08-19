Bonjour,

Pour inclure l’envoi des SSI non liées à des comptes/clients, il va falloir apporter quelques modifications au développement existant.

Voici les cas possibles que j’ai identifié pour la RUBIS des SSIs.
Ces cas doivent être pris en compte dans nos développements et le SIDU doit être mis à jour en fonction pour s’assurer qu’il est à jour :
1)	Identifier la mise à jour des SSI : Une SSI peut être mise à jour sans que les lignes dans la table Conf soient impactées. Pour l’identifier, il faut regarder l’importInsert / ImportUpdate dans la table des SSI.
2)	Identifier la suppression d’une SSI : Identifiable avec la DateFinValid. Une suppression de SSI met forcement à jour les lignes de la table Conf (confirmé avec Hélène DARMOUNI). 
En regardant les mises à jour dans CONF, on aura la maj dans SSI.
3)	Identifier les créations / mises à jour des SSi non liées à des comptes / clients : Ces lignes ne sont pas présentes dans la table Conf. Pour l’identifier, il faut regarder l’importInsert / ImportUpdate dans la table des SSI.
4)	Identifier une nouvelle liaison SSI : Une SSI qui est d’abord créée sans liaison puis qui est liée. Le SIDU doit supprimer la ligne non liée et garder les lignes issues de la liaison. 
Pour l’identifier le nouvel état, il faut regarder l’importInsert / ImportUpdate dans la table Conf.
L’ancien état doit être identifié et supprimé dans le SIDU.
5)	Identifier la mise à jour d’un compte ou d’un client dans la table Conf : La table Conf peut être mise à jour sans que la table SSI soit impactée. Pour l’identifier, il faut regarder l’importInsert / ImportUpdate dans la table Conf.
6)	La suppression d’un compte ou d’un client dans la table Conf : Idem avec le cas en dessus.


Pour être certains que le SIDU est à jour, il faut à la fois regarder les mises à jour de la table Conf et les mises à jour de la table SSI.
Les lignes dans la table des Conf ne peuvent pas exister sans équivalent dans la table des SSI.
Par contre, une ligne dans la table des SSI peut exister sans équivalent dans la table Conf.

Dans les lignes qui sont envoyées au SIDU, il faut différentier les SSI qui ont un équivalent dans la table des Conf et les SSI qui n’ont pas d’équivalent.
Si une SSI n’a pas d’équivalent dans la table Conf et qu’une mise à jour a lieu pour lui associer un compte/client, le SIDU doit pouvoir supprimer l’ancienne ligne et insérer les nouvelles.

Voici ce que je propose :
Pour pouvoir gérer tous les cas identifiés, je propose de mettre en place des ID_SIDU (REF_UNI_SIO) positifs si la SSI est liée à un compte/client et des ID négatifs si la SSI n’est pas liée à un compte.
L’objectif est d’avoir un seul ID unique et de pouvoir cibler facilement les SSI qui ne sont pas liées à la table CONF pour pouvoir les mettre à jour dans le SIDU.

Modification dans la procédure d’export :
Dans la procédure d’extraction, on partirait de toutes les lignes mises à jour dans la table des CONF en faisant la jointure avec la table des SSI.
Dans ce cas, on prendrait un ID_SIDU égal à l’ID technique de la table des Conf.
Le résultat serait à insérer dans une table temporaire et permettrait de traiter les cas 2, 5 et 6.

Dans un deuxième temps, il faut identifier toutes les mises à jour des SSI dont le SSI_Policy_ID n’est pas dans la table temp et qui a un équivalent dans la table CONF.
Dans ce cas, on prendrait un ID_SIDU égal à l’ID technique de la table des Conf et on rajouterai ce résultat dans la table temp.
Le résultat serait à insérer dans une table temporaire et permettrait de traiter le cas 1.

En dernier, il faut identifier les mises à jour / créations des SSI dont le SSI_Policy_ID n’est pas dans la table temp et qui n’a pas d’équivalent dans la table CONF.
Dans ce cas, on prendrait un ID_SIDU égal à l’ID technique de la table des SSI multiplié par -1. 
Le résultat serait à insérer dans la table temp et permettrait de traiter le cas 3.

Le contenu de la table temp pourra ensuite être envoyé vers le SIDU.

Le cas 4 serait traité dans un nouveau mapping SEMARCHY.

Modifications dans les mapping SEMARCHY :
Avec cette façon de faire, on aura tous les SSI non liées à des comptes avec des ID_SIDU négatifs et les SSI liées à des comptes avec des ID_SIDU positifs.
Dans la procédure d’extraction, tous les cas sont pris en compte sauf le cas 4. Pour le cas 4, lorsqu’un SSI non liée se lie à un compte / client, on aurait une ligne avec un ID négatif à supprimer dans la table ENT et les nouvelles lignes à insérer dans la table SRC.

Je propose de faire un nouvel mapping qui sera appelé en premier dans le process.
Ce mapping va identifier toutes les SSI_Policy_ID dans la table SRC avec un ID positif (Lignes SSI liées). Si ces SSI_Policy_ID sont dans la table ENT avec un ID_SIDU négatif, on prend les ID_SIDU négatifs et on les supprime dans la table ENT.
Ça voudra dire que la SSI a été liée à un compte. Le mapping pourra donc supprimer les lignes dans la table ENT car les lignes à jour se trouvent dans la table SRC.

Le mapping qu’on a déjà développé pourra rester presque identique et sera appelé après le nouveau mapping.

L’ancien état des SSI avant de se lier sera supprimé par le nouveau mapping et le dernier état serait inséré normalement avec le mapping déjà existant.

Point d’attention pour les mappings de SEMARCHY :
-	Dans le nouveau mapping a pour but de supprimer les anciennes lignes des SSI qui sont liés. La suppression doit se faire par la clé REF_UNI_SIO. Il faut donc aller chercher les ID_SIDU à supprimer et les utiliser pour faire la suppression.
-	L’ancien mapping doit être légèrement modifié. La vérification des doublons faite dans l’ancien mapping doit être faite dans le nouveau mapping (stage Gestion_Doublons à supprimer et à rajouter dans le nouveau mapping ):
 



J’ai l’impression qu’avec cette façon de faire, nous traitons tous les cas possibles et que la ré-entrance du mapping fonctionne correctement (lancement du mapping plusieurs fois de suite).
Si vous voyez des cas où ce fonctionnement ne marche pas, n’hésitez pas à me le dire.

Je mets en PJ le squelette de la nouvelle procédure d’extraction.

En attendant, j’ai fait en sorte d’envoyer des fichiers vide pour les SSI TBS et TSS de recette.
Les tables SIDU de recette devront être vidées et complètement renvoyées.

Cordialement,
Marcos PAYO

