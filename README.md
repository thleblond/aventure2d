### **Gestion des collision layers**
1 : obstacles fixes (sol, murs, rochers....)
2 : Personnage du Joueur
3 : objets (area2D), volants (area2D, Character2D), workplace (area2D) => zones d'interactions
4 : blocages temporaires (capture des lucioles)

sols/murs : layer 1, masque 1
perso : layer 2, masque 1 (bloque sur le sol et les obstacles) et 3 (signal de contact avec un objet)
objet : layer 3, masque 2 (signal de contact avec le perso)
milan : layer 3, pas de masque
luciole (Character2D): layer 3, masque 1 (bloque sur les murs), masque 4 (bloqué dans la lanterne)
InBag : layer ?, masque 2 (signal de contact avec un autre objet)
workplace : layer 3 (pour être détecté par Inbag)
passages (area2D) : layer 1(?), masque 2 (savoir qu'on est en contact avec le perso)

**Note** : InBagIcon est un Control donc non soumis aux collisions

