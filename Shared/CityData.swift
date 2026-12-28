/// Every built-in city: country code | time zone | cities.
/// A country with several time zones has a line for each.
enum CityData {
    static let lines = """
    AD|Europe/Andorra|Andorra la Vella
    AE|Asia/Dubai|Dubai,Abu Dhabi,Sharjah,Al Ain
    AF|Asia/Kabul|Kabul,Herat,Kandahar
    AG|America/Antigua|St. John's
    AL|Europe/Tirane|Tirana,Durrës
    AM|Asia/Yerevan|Yerevan
    AO|Africa/Luanda|Luanda
    AR|America/Argentina/Buenos_Aires|Buenos Aires,La Plata,Rosario,Mar del Plata
    AR|America/Argentina/Cordoba|Córdoba
    AR|America/Argentina/Mendoza|Mendoza
    AT|Europe/Vienna|Vienna,Graz,Linz,Salzburg,Innsbruck
    AU|Australia/Sydney|Sydney,Canberra,Newcastle,Wollongong
    AU|Australia/Melbourne|Melbourne,Geelong
    AU|Australia/Brisbane|Brisbane,Gold Coast,Cairns
    AU|Australia/Perth|Perth
    AU|Australia/Adelaide|Adelaide
    AU|Australia/Darwin|Darwin
    AU|Australia/Hobart|Hobart
    AZ|Asia/Baku|Baku
    BA|Europe/Sarajevo|Sarajevo,Banja Luka
    BB|America/Barbados|Bridgetown
    BD|Asia/Dhaka|Dhaka,Chittagong
    BE|Europe/Brussels|Brussels,Antwerp,Ghent,Bruges,Liège,Leuven
    BF|Africa/Ouagadougou|Ouagadougou
    BG|Europe/Sofia|Sofia,Plovdiv,Varna
    BH|Asia/Bahrain|Manama
    BI|Africa/Bujumbura|Bujumbura,Gitega
    BJ|Africa/Porto-Novo|Porto-Novo,Cotonou
    BM|Atlantic/Bermuda|Hamilton
    BN|Asia/Brunei|Bandar Seri Begawan
    BO|America/La_Paz|La Paz,Santa Cruz de la Sierra,Cochabamba,Sucre
    BR|America/Sao_Paulo|São Paulo,Rio de Janeiro,Brasília,Belo Horizonte,Curitiba,Porto Alegre,Campinas,Florianópolis
    BR|America/Bahia|Salvador
    BR|America/Fortaleza|Fortaleza
    BR|America/Recife|Recife
    BR|America/Manaus|Manaus
    BS|America/Nassau|Nassau
    BT|Asia/Thimphu|Thimphu
    BW|Africa/Gaborone|Gaborone
    BY|Europe/Minsk|Minsk
    BZ|America/Belize|Belize City,Belmopan
    CA|America/Toronto|Toronto,Ottawa,Montreal,Quebec City,Hamilton,London,Waterloo
    CA|America/Vancouver|Vancouver,Victoria,Surrey
    CA|America/Edmonton|Calgary,Edmonton
    CA|America/Winnipeg|Winnipeg
    CA|America/Regina|Regina,Saskatoon
    CA|America/Halifax|Halifax
    CA|America/St_Johns|St. John's
    CD|Africa/Kinshasa|Kinshasa
    CD|Africa/Lubumbashi|Lubumbashi
    CF|Africa/Bangui|Bangui
    CG|Africa/Brazzaville|Brazzaville
    CH|Europe/Zurich|Zurich,Geneva,Basel,Bern,Lausanne,Lucerne,Lugano
    CI|Africa/Abidjan|Abidjan,Yamoussoukro
    CL|America/Santiago|Santiago,Valparaíso,Concepción
    CM|Africa/Douala|Douala,Yaoundé
    CN|Asia/Shanghai|Shanghai,Beijing,Shenzhen,Guangzhou,Chengdu,Chongqing,Hangzhou,Nanjing,Suzhou,Tianjin,Wuhan,Wuxi,Xi'an,Xiamen,Qingdao,Dalian,Harbin
    CO|America/Bogota|Bogotá,Medellín,Cali,Cartagena,Barranquilla
    CR|America/Costa_Rica|San José,Heredia
    CU|America/Havana|Havana
    CV|Atlantic/Cape_Verde|Praia
    CY|Asia/Nicosia|Nicosia,Limassol,Larnaca
    CZ|Europe/Prague|Prague,Brno,Ostrava,Plzeň
    DE|Europe/Berlin|Berlin,Munich,Hamburg,Bremen,Cologne,Frankfurt,Stuttgart,Düsseldorf,Dortmund,Essen,Leipzig,Dresden,Hanover,Nuremberg,Bonn,Mannheim,Karlsruhe,Freiburg,Heidelberg,Aachen,Augsburg,Münster,Bielefeld,Kiel,Lübeck,Mainz,Wiesbaden,Rostock,Regensburg
    DJ|Africa/Djibouti|Djibouti
    DK|Europe/Copenhagen|Copenhagen,Aarhus,Odense,Aalborg
    DM|America/Dominica|Roseau
    DO|America/Santo_Domingo|Santo Domingo,Punta Cana
    DZ|Africa/Algiers|Algiers,Oran
    EC|America/Guayaquil|Quito,Guayaquil,Cuenca
    EE|Europe/Tallinn|Tallinn,Tartu
    EG|Africa/Cairo|Cairo,Alexandria,Giza,Luxor
    ER|Africa/Asmara|Asmara
    ES|Europe/Madrid|Madrid,Barcelona,Valencia,Seville,Bilbao,Málaga,Zaragoza,Granada,Palma
    ES|Atlantic/Canary|Las Palmas,Santa Cruz de Tenerife
    ET|Africa/Addis_Ababa|Addis Ababa
    FI|Europe/Helsinki|Helsinki,Espoo,Tampere,Turku,Oulu
    FJ|Pacific/Fiji|Suva,Nadi
    FM|Pacific/Pohnpei|Palikir
    FR|Europe/Paris|Paris,Lyon,Marseille,Toulouse,Nice,Bordeaux,Lille,Nantes,Strasbourg,Montpellier,Grenoble,Rennes,Cannes
    GA|Africa/Libreville|Libreville
    GB|Europe/London|London,Manchester,Birmingham,Edinburgh,Glasgow,Liverpool,Leeds,Bristol,Cambridge,Oxford,Cardiff,Belfast,Newcastle,Sheffield,Nottingham,Southampton,Brighton,Aberdeen
    GD|America/Grenada|St. George's
    GE|Asia/Tbilisi|Tbilisi,Batumi
    GH|Africa/Accra|Accra,Kumasi
    GI|Europe/Gibraltar|Gibraltar
    GL|America/Nuuk|Nuuk
    GM|Africa/Banjul|Banjul
    GN|Africa/Conakry|Conakry
    GQ|Africa/Malabo|Malabo
    GR|Europe/Athens|Athens,Thessaloniki,Patras,Heraklion
    GT|America/Guatemala|Guatemala City
    GU|Pacific/Guam|Hagåtña
    GW|Africa/Bissau|Bissau
    GY|America/Guyana|Georgetown
    HK|Asia/Hong_Kong|Hong Kong
    HN|America/Tegucigalpa|Tegucigalpa,San Pedro Sula
    HR|Europe/Zagreb|Zagreb,Split,Dubrovnik
    HT|America/Port-au-Prince|Port-au-Prince
    HU|Europe/Budapest|Budapest,Debrecen
    ID|Asia/Jakarta|Jakarta,Bandung,Surabaya,Yogyakarta,Medan
    ID|Asia/Makassar|Bali,Denpasar,Makassar
    ID|Asia/Jayapura|Jayapura
    IE|Europe/Dublin|Dublin,Cork,Galway,Limerick
    IL|Asia/Jerusalem|Tel Aviv,Jerusalem,Haifa,Beersheba,Eilat,Netanya,Herzliya,Nazareth,Ashdod,Rishon LeZion,Petah Tikva,Ra'anana,Yokneam,Caesarea
    IN|Asia/Kolkata|Mumbai,Bangalore,Delhi,New Delhi,Kolkata,Chennai,Hyderabad,Pune,Ahmedabad,Jaipur,Kochi,Gurgaon,Noida,Lucknow,Goa,Chandigarh
    IQ|Asia/Baghdad|Baghdad,Basra,Erbil
    IR|Asia/Tehran|Tehran,Mashhad,Isfahan,Shiraz
    IS|Atlantic/Reykjavik|Reykjavik
    IT|Europe/Rome|Rome,Milan,Naples,Turin,Florence,Venice,Bologna,Genoa,Verona,Palermo,Catania,Bari,Pisa,Trieste
    JM|America/Jamaica|Kingston,Montego Bay
    JO|Asia/Amman|Amman,Aqaba
    JP|Asia/Tokyo|Tokyo,Osaka,Kyoto,Yokohama,Nagoya,Sapporo,Fukuoka,Kobe,Hiroshima,Sendai,Kumamoto
    KE|Africa/Nairobi|Nairobi,Mombasa
    KG|Asia/Bishkek|Bishkek
    KH|Asia/Phnom_Penh|Phnom Penh,Siem Reap
    KI|Pacific/Tarawa|Tarawa
    KM|Indian/Comoro|Moroni
    KN|America/St_Kitts|Basseterre
    KP|Asia/Pyongyang|Pyongyang
    KR|Asia/Seoul|Seoul,Busan,Incheon,Daegu,Daejeon,Gwangju,Suwon
    KW|Asia/Kuwait|Kuwait City
    KY|America/Cayman|George Town
    KZ|Asia/Almaty|Almaty,Astana
    LA|Asia/Vientiane|Vientiane,Luang Prabang
    LB|Asia/Beirut|Beirut,Tripoli
    LC|America/St_Lucia|Castries
    LI|Europe/Vaduz|Vaduz
    LK|Asia/Colombo|Colombo,Kandy
    LR|Africa/Monrovia|Monrovia
    LS|Africa/Maseru|Maseru
    LT|Europe/Vilnius|Vilnius,Kaunas
    LU|Europe/Luxembourg|Luxembourg
    LV|Europe/Riga|Riga
    LY|Africa/Tripoli|Tripoli,Benghazi
    MA|Africa/Casablanca|Casablanca,Rabat,Marrakesh,Fez,Tangier
    MC|Europe/Monaco|Monaco
    MD|Europe/Chisinau|Chișinău
    ME|Europe/Podgorica|Podgorica
    MG|Indian/Antananarivo|Antananarivo
    MH|Pacific/Majuro|Majuro
    MK|Europe/Skopje|Skopje
    ML|Africa/Bamako|Bamako
    MM|Asia/Yangon|Yangon,Mandalay,Naypyidaw
    MN|Asia/Ulaanbaatar|Ulaanbaatar
    MO|Asia/Macau|Macau
    MR|Africa/Nouakchott|Nouakchott
    MT|Europe/Malta|Valletta
    MU|Indian/Mauritius|Port Louis
    MV|Indian/Maldives|Malé
    MW|Africa/Blantyre|Lilongwe,Blantyre
    MX|America/Mexico_City|Mexico City,Guadalajara,Puebla,Querétaro,Oaxaca
    MX|America/Monterrey|Monterrey
    MX|America/Cancun|Cancún
    MX|America/Merida|Mérida
    MX|America/Tijuana|Tijuana
    MY|Asia/Kuala_Lumpur|Kuala Lumpur,Penang,Johor Bahru,Ipoh,Malacca
    MY|Asia/Kuching|Kuching,Kota Kinabalu
    MZ|Africa/Maputo|Maputo
    NA|Africa/Windhoek|Windhoek
    NE|Africa/Niamey|Niamey
    NG|Africa/Lagos|Lagos,Abuja,Kano,Ibadan,Port Harcourt
    NI|America/Managua|Managua
    NL|Europe/Amsterdam|Amsterdam,Rotterdam,The Hague,Utrecht,Eindhoven,Groningen,Maastricht,Delft
    NO|Europe/Oslo|Oslo,Bergen,Trondheim,Stavanger,Tromsø
    NP|Asia/Kathmandu|Kathmandu,Pokhara
    NR|Pacific/Nauru|Yaren
    NZ|Pacific/Auckland|Auckland,Wellington,Christchurch,Queenstown,Dunedin,Hamilton
    OM|Asia/Muscat|Muscat,Salalah
    PA|America/Panama|Panama City
    PE|America/Lima|Lima,Cusco,Arequipa
    PF|Pacific/Tahiti|Papeete
    PG|Pacific/Port_Moresby|Port Moresby
    PH|Asia/Manila|Manila,Cebu,Davao,Quezon City,Baguio
    PK|Asia/Karachi|Karachi,Lahore,Islamabad,Rawalpindi,Faisalabad
    PL|Europe/Warsaw|Warsaw,Kraków,Gdańsk,Wrocław,Poznań,Łódź,Katowice
    PR|America/Puerto_Rico|San Juan
    PS|Asia/Hebron|Ramallah,Bethlehem,Hebron
    PS|Asia/Gaza|Gaza
    PT|Europe/Lisbon|Lisbon,Porto,Braga,Coimbra,Faro
    PT|Atlantic/Azores|Ponta Delgada
    PT|Atlantic/Madeira|Funchal
    PW|Pacific/Palau|Ngerulmud
    PY|America/Asuncion|Asunción
    QA|Asia/Qatar|Doha
    RO|Europe/Bucharest|Bucharest,Cluj-Napoca,Timișoara,Iași,Brașov
    RS|Europe/Belgrade|Belgrade,Novi Sad,Niš
    RU|Europe/Moscow|Moscow,Saint Petersburg,Kazan,Sochi
    RU|Asia/Yekaterinburg|Yekaterinburg
    RU|Asia/Novosibirsk|Novosibirsk
    RU|Asia/Vladivostok|Vladivostok
    RW|Africa/Kigali|Kigali
    SA|Asia/Riyadh|Riyadh,Jeddah,Mecca,Medina,Dammam
    SB|Pacific/Guadalcanal|Honiara
    SC|Indian/Mahe|Victoria
    SD|Africa/Khartoum|Khartoum
    SE|Europe/Stockholm|Stockholm,Gothenburg,Malmö,Uppsala,Lund,Linköping
    SG|Asia/Singapore|Singapore
    SI|Europe/Ljubljana|Ljubljana,Maribor
    SK|Europe/Bratislava|Bratislava,Košice
    SL|Africa/Freetown|Freetown
    SM|Europe/San_Marino|San Marino
    SN|Africa/Dakar|Dakar
    SO|Africa/Mogadishu|Mogadishu
    SR|America/Paramaribo|Paramaribo
    SS|Africa/Juba|Juba
    ST|Africa/Sao_Tome|São Tomé
    SV|America/El_Salvador|San Salvador
    SY|Asia/Damascus|Damascus,Aleppo
    SZ|Africa/Mbabane|Mbabane
    TD|Africa/Ndjamena|N'Djamena
    TG|Africa/Lome|Lomé
    TH|Asia/Bangkok|Bangkok,Chiang Mai,Phuket,Pattaya
    TJ|Asia/Dushanbe|Dushanbe
    TL|Asia/Dili|Dili
    TM|Asia/Ashgabat|Ashgabat
    TN|Africa/Tunis|Tunis,Sfax
    TO|Pacific/Tongatapu|Nukuʻalofa
    TR|Europe/Istanbul|Istanbul,Ankara,Izmir,Antalya,Bursa
    TT|America/Port_of_Spain|Port of Spain
    TV|Pacific/Funafuti|Funafuti
    TW|Asia/Taipei|Taipei,Hsinchu,Taichung,Tainan,Kaohsiung
    TZ|Africa/Dar_es_Salaam|Dar es Salaam,Dodoma,Zanzibar
    UA|Europe/Kiev|Kyiv,Lviv,Odesa,Kharkiv,Dnipro
    UG|Africa/Kampala|Kampala,Entebbe
    US|America/New_York|New York,Boston,Washington,Philadelphia,Atlanta,Miami,Orlando,Tampa,Jacksonville,Charlotte,Raleigh,Pittsburgh,Baltimore,Buffalo,Rochester,Cleveland,Columbus,Cincinnati,Richmond,Hartford,Providence,Charleston,Savannah,Burlington,Portland (Maine)
    US|America/Detroit|Detroit,Ann Arbor
    US|America/Kentucky/Louisville|Louisville
    US|America/Indiana/Indianapolis|Indianapolis
    US|America/Chicago|Chicago,Dallas,Houston,Austin,San Antonio,Fort Worth,Minneapolis,St. Louis,Kansas City,Milwaukee,Madison,Nashville,Memphis,New Orleans,Oklahoma City,Omaha,Birmingham,Des Moines
    US|America/Denver|Denver,Boulder,Colorado Springs,Salt Lake City,Albuquerque,Santa Fe,El Paso
    US|America/Boise|Boise
    US|America/Phoenix|Phoenix,Tucson,Scottsdale
    US|America/Los_Angeles|Los Angeles,San Francisco,San Diego,San Jose,Seattle,Portland,Las Vegas,Sacramento,Oakland,Palo Alto,Irvine,Spokane,Reno
    US|America/Anchorage|Anchorage,Fairbanks
    US|Pacific/Honolulu|Honolulu
    UY|America/Montevideo|Montevideo,Punta del Este
    UZ|Asia/Tashkent|Tashkent
    UZ|Asia/Samarkand|Samarkand
    VA|Europe/Vatican|Vatican City
    VC|America/St_Vincent|Kingstown
    VE|America/Caracas|Caracas,Maracaibo
    VN|Asia/Ho_Chi_Minh|Ho Chi Minh City,Da Nang
    VN|Asia/Bangkok|Hanoi
    VU|Pacific/Efate|Port Vila
    WS|Pacific/Apia|Apia
    XK|Europe/Belgrade|Pristina
    YE|Asia/Aden|Sanaa,Aden
    ZA|Africa/Johannesburg|Johannesburg,Cape Town,Durban,Pretoria
    ZM|Africa/Lusaka|Lusaka
    ZW|Africa/Harare|Harare,Bulawayo
    """

    /// Other names people type for a country, besides the one iOS uses.
    static let otherNames = [
        "AE": "UAE", "CD": "DR Congo", "CI": "Ivory Coast", "CZ": "Czech Republic",
        "GB": "UK Great Britain England Scotland Wales Northern Ireland", "KR": "South Korea",
        "MK": "Macedonia", "MM": "Burma", "NL": "Holland", "SZ": "Swaziland",
        "TR": "Turkey", "US": "USA America", "VA": "Vatican",
    ]
}
