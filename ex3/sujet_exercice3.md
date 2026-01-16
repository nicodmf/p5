# Déployez et suivez l'Infrastructure-as-Code grâce à Terraform, Ansible et un stack ELK - OpenClassrooms

![Exercice - Mettez en œuvre une solution Cloud avec AWS ou Azure pour garantir la disponibilité et la performance du SI](https://user.oc-static.com/upload/2025/10/10/17601012724276_Section%20exercice.png)

## Prêt à résoudre l’exercice ?

Dans cet exercice, vous allez explorer un composant fondamental pour garantir la disponibilité continue et la performance optimale d’une plateforme web : **l’équilibreur de charge**, communément appelé “load-balancer”. 

Cet outil répartit la charge des utilisateurs accédant à un service web sur plusieurs instances (serveurs, conteneurs) hébergeant la même application. Il permet ainsi de **gérer efficacement des afflux massifs de trafic** tout en évitant d'utiliser des machines puissantes et coûteuses.

Nous allons nous concentrer sur [HAProxy](https://www.haproxy.org/), l’un des logiciels de répartition de charge populaire et adopté dans l’industrie. HAProxy est reconnu pour sa robustesse et sa flexibilité. Il est pertinent pour la mise en place d’un load-balancer en environnement de production.

Dans cet exercice, vous apprendrez à configurer un serveur HAProxy et à comprendre ce qui en fait un outil indispensable pour une architecture web scalable et résiliente. 

Vous découvrirez comment HAProxy peut être configuré pour : 

-   distribuer les requêtes des utilisateurs entre plusieurs instances de votre application, 
    
-   surveiller la santé de ces instances, 
    
-   et rediriger le trafic en cas de défaillance d'une d'entre elles.
    

Cet exercice vous guidera dans le processus de configuration de base de HAProxy. 

L'objectif est de vous permettre de comprendre comment un load-balancer peut être intégré dans une architecture web pour améliorer la fiabilité et la performance globale de vos services.

Cet exercice est entièrement guidé. Vous pouvez suivre les étapes ci-dessous.

## **Étapes**

Mode “Local” : Dans ce mode, vous allez installer et configurer l’infrastructure de travail en utilisant Docker-Compose. Ce mode est idéal si vous souhaitez travailler sur votre propre machine ou sur un serveur local.Mode “Cloud” : Dans ce mode, vous allez utiliser le service EC2 proposé par AWS. Ce mode est idéal si vous souhaitez travailler sur une plateforme d’hébergement reconnue et très largement utilisée dans le secteur.


### Étape 1 - Démarrez votre environnement

#### **Description :** 

Vous devez maintenant démarrer votre environnement. Placez-vous dans le répertoire \`Exercice\_3\` du dépôt GitHub utilisé à l’exercice 1 et lisez attentivement le fichier \`README.md\` présent dans celui-ci. 

Que vous choisissiez le **mode local ou le mode cloud**, **l’architecture déployée sera équivalente**, à savoir:

-   Un serveur load-balancer utilisant HAProxy
    
-   Deux instances de la même application web, dans le cadre de l’exercice, une simple page proposée par le démonstrateur [\`nginxdemos/hello\`](https://hub.docker.com/r/nginxdemos/hello/)
    

En fonction de votre choix, suivez les instructions présentes dans le fichier README et démarrez votre environnement.

#### **Prérequis :**

-   Avoir cloné le dépôt du starter-kit sur votre machine.
-   Avoir choisi l’option qui correspond le mieux à vos contraintes.
    

#### **Résultat attendu** 

Votre environnement est démarré et vous pouvez accéder aux différentes machines/conteneurs de votre infrastructure de travail en suivant les instructions données dans le README du mode que vous avez choisi.

  
#### **Recommandations** 

-   Si vous avez des difficultés à démarrer l’environnement avec une des options, essayez de basculer sur l’autre.
-   Les étapes suivantes sont identiques quelle que soit l’option choisie.
    

#### **Points de vigilance** 

-   Le démarrage de l’environnement sur AWS peut prendre un peu de temps, restez patient ! Cependant si le démarrage vous parait particulièrement long, n’hésitez pas à aller vérifier sur la console AWS en ligne.
    

#### **Outils**

-   [Docker](https://www.docker.com/) (mode Local)    
-   Docker-Compose (mode Local)    
-   [Terraform](https://www.terraform.io/) (mode Cloud)    
-   [AWS](https://aws.amazon.com/fr/) (mode Cloud)
    

### Étape 2 - Configurez le load - balancer

Votre infrastructure est en place. Il est maintenant temps de configurer votre serveur HAProxy afin que celui-ci remplisse son rôle de passerelle et de répartiteur de charge.

Éditez votre fichier \`haproxy.cfg\` afin:

-   que le serveur HAProxy écoute sur le port 80 et qu’il vous soit accessible avec votre navigateur ;
    
-   qu’il répartisse la charge en alternance entre les deux serveurs applicatifs.
    

Utilisez pour cela les éléments d’information fournis dans les ressources de cette étape.

#### **Prérequis** 

-   Disposer d'un environnement démarré constitué du serveur HAProxy et des deux serveurs applicatifs.
    

#### **Résultat attendu** 

Le load-balancer est configuré et répartit la charge sur les instances de service : chaque serveur applicatif devrait recevoir à tour de rôle une requête, matérialisée par le changement d’adresse IP (Server address) et de nom d’hôte (Server name) à chaque rafraîchissement de page. 

Le load-balancer est donc configuré pour répartir les requêtes de manière équilibrée entre les deux serveurs applicatifs, assurant ainsi une performance constante et une disponibilité élevée.

![Page par défaut d'un serveur web utilisant NGINX](https://user.oc-static.com/upload/2024/08/30/17250262365556_Capture%20d%E2%80%99e%CC%81cran%202024-08-30%20a%CC%80%2015.56.02-min.png)

#### **Points de vigilance**

-   Assurez-vous de la répartition correcte de la charge.
    
-   Vérifiez la stabilité et la performance après configuration.
    

  
#### **Outils**

-   [HAProxy](https://www.haproxy.org/)
    

#### **Ressources** 

-   Répartition de charge du serveur HAProxy : [HAProxy - Load balance your servers](https://www.haproxy.com/blog/haproxy-configuration-basics-load-balance-your-servers) 
    
-   Configuration d’un serveur HAProxy [Documentation HAProxy](https://docs.haproxy.org/2.4/configuration.html) 
    

### Étape 3 – Configurez les règles de vérification de l'état de santé

#### **Description**

Pour garantir que votre load-balancer **HAProxy** réagisse correctement aux dysfonctionnements des services applicatifs, configurez des règles de vérification de l’état de santé. Cela permet à **HAProxy** de surveiller en continu l’état de vos services et d’assurer une répartition adéquate des requêtes, même en cas de défaillance.

#### **Prérequis** 

-   Avoir une configuration **HAProxy** fonctionnelle, assurant déjà la répartition de charge sur les deux services applicatifs.

#### **Résultat attendu** 

-   Configuration des règles de vérification de l’état de santé : 
    

-   Ajoutez des règles dans votre fichier haproxy.cfg pour surveiller l’état de santé de vos services applicatifs. 
    
-   **HAProxy** offre différentes méthodes pour effectuer ces vérifications, telles que les sondes **HTTP**, **TCP** ou les scripts personnalisés.    

#### **Recommandations** 

-   **Étudiez les stratégies de vérification de l’état de santé :** Analysez les options disponibles dans **HAProxy** et choisissez celles qui sont les plus adaptées à votre contexte. Considérez la réactivité des vérifications pour minimiser les interruptions perçues par l’utilisateur.
    

#### **Points de vigilance** 

-   **Fausses alertes :** Une configuration trop sensible peut entraîner des fausses alertes, où un service est considéré comme défaillant alors qu'il est en réalité fonctionnel.
    

#### **Outils** 

-   [HAProxy](https://www.haproxy.org/)
    

#### **Ressources**

[Documentation HAProxy](https://docs.haproxy.org/2.4/configuration.html)

### Étape 4 – Testez et vérifiez la réaction de HAProxy

#### **Description**

Après avoir configuré les règles de vérification, il est essentiel de tester leur efficacité en simulant des pannes et en observant la réaction de **HAProxy**. Cette étape permet de s’assurer que le load-balancer réoriente correctement les requêtes en cas de défaillance d’une instance, et qu’il intègre à nouveau les services restaurés.

#### **Objectifs** 

-   **Simuler et observer une panne :** Arrêtez manuellement l’une des instances de l’application et observez comment **HAProxy** réoriente les requêtes vers l’autre instance.
    
-   **Vérifier la reprise après incident :** Après avoir redémarré l’instance défaillante, assurez-vous que **HAProxy** détecte la restauration du service et recommence à distribuer les requêtes vers celui-ci.
    

#### **Prérequis** 

-   Avoir configuré les règles de vérification de l’état de santé dans **HAProxy**.
    

#### **Résultat attendu**

Le serveur **HAProxy** doit détecter automatiquement l’indisponibilité de l’un des services applicatifs et ajuster la répartition de la charge en conséquence. Une fois le service restauré, **HAProxy** doit le réintégrer dans la rotation des requêtes sans intervention manuelle. Télécharger le fichier de configuration ‘haproxy.cfg’ qui sera à transmettre en livrable.

##### **Recommandations** 

-   **Testez différentes configurations :** Expérimentez avec les paramètres de timeout et les intervalles de vérification pour trouver l’équilibre entre réactivité et stabilité.
    

##### **Points de vigilance** 

-   **Impact sur les performances :** Des vérifications trop fréquentes peuvent impacter les performances globales du serveur. Assurez-vous de calibrer ces vérifications en fonction des besoins réels.
    

**Outils :** 

-   [HAProxy](https://www.haproxy.org/)
    

**Ressources :** 

-   [Health Checks](https://www.haproxy.com/documentation/haproxy-configuration-tutorials/service-reliability/health-checks/) - Documentation officielle HAProxy
    

#### Vérifiez votre travail et faites le point avec votre mentor

Pour vérifier que vous n’avez rien oublié dans la réalisation de votre exercice, téléchargez et complétez [la fiche d’autoévaluation](https://s3.eu-west-1.amazonaws.com/course.oc-static.com/projects/DevOps/FAE+P5+Expert+DevOps+editable.pdf).

Parlez-en avec votre mentor durant votre dernière session de mentorat.
