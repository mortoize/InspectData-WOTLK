# Közös sor és elsőbbség

A szolgáltatás az automatikus olvasásokat egy közös natív NotifyInspect soron ütemezi. Azonos karakterhez a kérések egy sorbejegyzést használnak. A kézi Inspect elsőbbséget kap. A kifejezetten megnyitott inspect vagy aktív tooltip adata a háttérmunkát megelőzheti. Az automatikus olvasás harcban vár, és a játék inspectelhetőségi ellenőrzését használja.

A kérések között legalább három másodperc telik el. A függő kérés hét másodperc után lejárhat, a háttérmunka később újrapróbálkozhat. Egy elérhetetlen csoporttag mellett a szolgáltatás a többi elérhető taggal folytathatja. Ha elfogy a függő munka, az ütemező leáll.

A választ az eredeti GUID-hoz köti, és közzététel előtt ellenőrzi. Ha például Alice után Bob fölé viszed az egeret, Alice késő válaszát nem rendeli Bobhoz. Célpontváltás, hiányos itemadat vagy eltérő talentösszeg újabb olvasást igényelhet.
