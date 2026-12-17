function c=chapter11_cases(name)
% delta=4 on the high precision common test set: x,d,y,w need I=2;
% e needs I=1 (sign included). Full precision downstream guards are inherited.
c=struct('name',name,'L',16,'Ix',2,'Id',2,'Iy',2,'Ie',1,'Iw',2, ...
 'rounding','ROUND','overflow','SAT','HP',false);
if contains(name,'P1'),c.L=14;elseif contains(name,'P2'),c.L=12;end
if contains(name,'TRUNC'),c.rounding='TRUNC';end
if contains(name,'WRAP'),c.overflow='WRAP';end
if strcmp(name,'A3_LEGACY'),c.Ie=2;end
if strcmp(name,'HIGH_PRECISION'),c.HP=true;end
end
