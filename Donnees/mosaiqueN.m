function Imos = mosaiqueN(images, Hs)
% images : I1 à IN
% Hs{k}  : homographie repere de reference vers image k

N = numel(images);

% Taille de la mosaique finale
coins = [];
for i = 1:N
    [nbl,nbc,~] = size(images{i});
    c = [1 1; nbc 1; nbc nbl; 1 nbl];
    coins = [coins; appliquerHomographie(inv(Hs{i}), c)]; %On applique l'homographie au coins de l'image i grace a inv(HS{i}) qui est l'homographie de i vers k
end
xmin = floor(min(coins(:,1)));  xmax = ceil(max(coins(:,1)));
ymin = floor(min(coins(:,2)));  ymax = ceil(max(coins(:,2)));

%va contenir les coordonnées (x, y) de chaque pixel de la mosaïque
[X,Y] = meshgrid(xmin:xmax, ymin:ymax);
xy = [X(:) Y(:)];
[nblM,nbcM] = size(X);
nch = size(images{1},3);

num = zeros(nblM,nbcM,nch);
den = zeros(nblM,nbcM);

for i = 1:N
    Ii = double(images{i});
    [nbl,nbc,~] = size(Ii);

    % Position des pixels de la mosaique dans l'image i
    xyi = appliquerHomographie(Hs{i}, xy);
    xi = reshape(round(xyi(:,1)), nblM, nbcM);
    yi = reshape(round(xyi(:,2)), nblM, nbcM);
    
    %vérification si la psotion xi,yi tombe dans l'image i
    valide = xi>=1 & xi<=nbc & yi>=1 & yi<=nbl;

    % distance aux bords de l'image i (vaut 0 si hors de l'image)
    w = zeros(nblM,nbcM);
    w(valide) = min(xi(valide), nbc-xi(valide)+1) .* min(yi(valide), nbl-yi(valide)+1);
    
    %moyenne pondérée pour plusieurs images RGB
    idx = sub2ind([nbl nbc], yi(valide), xi(valide));
    for c = 1:nch
        Ic = Ii(:,:,c);
        couche = zeros(nblM,nbcM);
        couche(valide) = Ic(idx); %On recopie les valeurs des pixels de Ic dans mosaique aux bonnes positions
        num(:,:,c) = num(:,:,c) + w .* couche; %on ajoute la contribution du pixel de l'image IC au calcul de la valeur du pixel de la mosaïque
    end
    den = den + w; %somme des poids pour calcul de la moyenne
end

% Moyenne ponderee (si den = 0 alors reste noir)
Imos = zeros(nblM,nbcM,nch);
ok = den > 0; %masque pour recupérer pixel dont denominateur n'est pas nul (pixel non noir dans mosaïque finale)
for c = 1:nch
    tmp = zeros(nblM,nbcM);
    nc = num(:,:,c);
    tmp(ok) = nc(ok) ./ den(ok);
    Imos(:,:,c) = tmp;
end
Imos = uint8(Imos);
end