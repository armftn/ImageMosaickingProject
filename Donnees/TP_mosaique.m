clear all;
close all;

% Images paysage
Im1 = imread('cancale1.pgm');
Im2 = imread('cancale2.pgm');
Im3 = imread('cancale3.pgm');
Im1_coul = imread('cancale1.jpg');
Im2_coul = imread('cancale2.jpg');
Im3_coul = imread('cancale3.jpg');

% Images voiture
%Im2_coul = imread('voiture_1.jpg');
%Im1_coul = imread('voiture_2.jpg');
%Im2 = rgb2gray(Im2_coul);
%Im1 = rgb2gray(Im1_coul);

% Affichage des deux premières images en niveaux de gris
figure;
affichage_image(Im1,'Image 1',1,2,1);
affichage_image(Im2,'Image 2',1,2,2);

% Choix des parametres
TailleFenetre = 20; %20 pour voiture
NbPoints = 100;
k = 0.05;
seuil = 0.8; %0.8 pour voiture


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Detection des points d'interet avec Harris %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% A DECOMMENTER POUR OBSERVER LA DETECTION DE HARRIS
[XY_1,Res_1] = harris(Im1,TailleFenetre,NbPoints,k);
[XY_2,Res_2] = harris(Im2,TailleFenetre,NbPoints,k);
figure;
affichage_POI(Im1,XY_1,'POI Image 1',1,2,1);
affichage_POI(Im2,XY_2,'POI Image 2',1,2,2);


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Appariement des points d'interet %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% A DECOMMENTER POUR OBSERVER LA MISE EN CORRESPONDANCE 
% avec/sans verification des contraintes
[XY_C1,XY_C2] = apparier_POI(Im1,XY_1,Im2,XY_2,TailleFenetre,seuil);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Estimation (et verification) de l'homographie %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% A DECOMMENTER QUAND HOMOGRAPHIE AURA ETE COMPLETEE
H = homographie(XY_C1,XY_C2)

%%%%%%%%%%%%%%%%%%%%%%%%%
% Calcul de la mosaique %
%%%%%%%%%%%%%%%%%%%%%%%%%
% A DECOMMENTER QUAND HOMOGRAPHIE AURA ETE VALIDEE
Imos = mosaique(Im1,Im2,H);
figure; 
affichage_image(uint8(Imos),'Mosaique obtenue a partir des 2 images initiales',1,1,1);
% SAUVEGARDE DE LA MOSAIQUE A DEUX IMAGES
imwrite(uint8(Imos),'mosaique2.pgm');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Version 2 pour la reconstruction                %
% A DECOMMENTER QUAND MOSAIQUEBIS AURA ETE ECRITE %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
Imosbis = mosaiquebis(Im1,Im2,H);
figure; 
affichage_image(uint8(Imosbis),'Mosaique obtenue a partir des 2 images initiales (version 2)',1,1,1);
% SAUVEGARDE DE LA MOSAIQUE A DEUX IMAGES VERSION 2
imwrite(uint8(Imosbis),'mosaique2_bis.pgm');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Version 3 pour la reconstruction avec les couleurs R, G et B %
% A DECOMMENTER QUAND MOSAIQUECOUL AURA ETE ECRITE             %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
 Imoscoul = mosaiquecoul(Im1_coul,Im2_coul,H);
 figure;
 affichage_image(uint8(Imoscoul),'Mosaique obtenue a partir des 2 images couleur initiales (version 2)',1,1,1);
% SAUVEGARDE DE LA MOSAIQUE A DEUX IMAGES EN COULEUR VERSION 2
 imwrite(uint8(Imoscoul),'mosaique2_coul.png');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Version 4 pour la reconstruction avec 3 images %  
% en couleurs et/ou en niveaux de gris           %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% À COMPLETER % 

%% Mosaïque plusieurs images

% Homographie I1 I2
[XY_1,~] = harris(Im1,TailleFenetre,NbPoints,k);
[XY_2,~] = harris(Im2,TailleFenetre,NbPoints,k);
[XY_C1,XY_C2] = apparier_POI(Im1,XY_1,Im2,XY_2,TailleFenetre,seuil);
H12 = homographie(XY_C1,XY_C2);

% Homographie I2 I3
[XY_2b,~] = harris(Im2,TailleFenetre,NbPoints,k);
[XY_3,~]  = harris(Im3,TailleFenetre,NbPoints,k);
[XY_C2b,XY_C3] = apparier_POI(Im2,XY_2b,Im3,XY_3,TailleFenetre,seuil);
H23 = homographie(XY_C2b,XY_C3);

% Normalisation
H12 = H12/H12(3,3);
H23 = H23/H23(3,3);

% Repere de reference = image 2
%On choisit une image comme repère commun, son système de coordonnées devient celui de la mosaïque. 
% Toutes les autres images sont exprimées par rapport à elle.
Hs = {inv(H12), eye(3), H23}; % inv(H12) IM2 -> IM1 et H23 IM2->IM3

Imos3_gris = mosaiqueN({Im1,Im2,Im3}, Hs);
Imos3_coul = mosaiqueN({Im1_coul,Im2_coul,Im3_coul}, Hs);

figure; imshow(Imos3_gris); title('Mosaique 3 images (niveaux de gris)');
figure; imshow(Imos3_coul); title('Mosaique 3 images (couleur)');
% SAUVEGARDE DES MOSAIQUES A TROIS IMAGES
imwrite(Imos3_gris,'mosaique3_gris.pgm');
imwrite(Imos3_coul,'mosaique3_coul.jpg');
