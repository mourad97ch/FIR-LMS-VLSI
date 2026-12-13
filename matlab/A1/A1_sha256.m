function value=A1_sha256(file)
f=fopen(file,'rb');assert(f~=-1);c=onCleanup(@()fclose(f));
bytes=fread(f,Inf,'*uint8');md=java.security.MessageDigest.getInstance('SHA-256');
md.update(bytes);digest=typecast(md.digest(),'uint8');
value=lower(reshape(dec2hex(digest,2).',1,[]));
end
