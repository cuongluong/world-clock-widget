import Foundation

/// Where each city is, so the widget can place the sun in its sky.
/// City positions come from GeoNames (geonames.org, CC BY 4.0); time zone
/// positions from the IANA time zone database (public domain).
enum CityCoordinates {
    /// City id ("time zone#name") | latitude | longitude.
    private static let cityLines = """
    Europe/Andorra#Andorra la Vella|42.51|1.52
    Asia/Dubai#Dubai|25.08|55.31
    Asia/Dubai#Abu Dhabi|24.45|54.40
    Asia/Dubai#Sharjah|25.34|55.41
    Asia/Kabul#Kabul|34.53|69.17
    Asia/Kabul#Herat|34.35|62.20
    Asia/Kabul#Kandahar|31.61|65.71
    Europe/Tirane#Tirana|41.33|19.82
    Europe/Tirane#Durrës|41.32|19.45
    Asia/Yerevan#Yerevan|40.18|44.51
    Africa/Luanda#Luanda|-8.84|13.23
    America/Argentina/Buenos_Aires#Buenos Aires|-34.61|-58.38
    America/Argentina/Buenos_Aires#La Plata|-34.92|-57.95
    America/Argentina/Buenos_Aires#Rosario|-32.95|-60.64
    America/Argentina/Buenos_Aires#Mar del Plata|-38.00|-57.56
    America/Argentina/Cordoba#Córdoba|-31.41|-64.19
    America/Argentina/Mendoza#Mendoza|-32.89|-68.85
    Europe/Vienna#Vienna|48.21|16.37
    Europe/Vienna#Graz|47.07|15.45
    Europe/Vienna#Linz|48.31|14.29
    Europe/Vienna#Salzburg|47.80|13.04
    Europe/Vienna#Innsbruck|47.26|11.39
    Australia/Sydney#Sydney|-33.87|151.21
    Australia/Sydney#Canberra|-35.28|149.13
    Australia/Sydney#Newcastle|-32.93|151.78
    Australia/Sydney#Wollongong|-34.42|150.89
    Australia/Melbourne#Melbourne|-37.81|144.96
    Australia/Melbourne#Geelong|-38.15|144.36
    Australia/Brisbane#Brisbane|-27.47|153.03
    Australia/Brisbane#Gold Coast|-28.00|153.43
    Australia/Brisbane#Cairns|-16.92|145.77
    Australia/Perth#Perth|-31.95|115.86
    Australia/Adelaide#Adelaide|-34.93|138.60
    Australia/Darwin#Darwin|-12.46|130.84
    Australia/Hobart#Hobart|-42.88|147.33
    Asia/Baku#Baku|40.38|49.89
    Europe/Sarajevo#Sarajevo|43.85|18.36
    Europe/Sarajevo#Banja Luka|44.78|17.19
    America/Barbados#Bridgetown|13.11|-59.62
    Asia/Dhaka#Dhaka|23.71|90.41
    Europe/Brussels#Brussels|50.85|4.35
    Europe/Brussels#Liège|50.63|5.57
    Europe/Brussels#Leuven|50.88|4.70
    Africa/Ouagadougou#Ouagadougou|12.37|-1.53
    Europe/Sofia#Sofia|42.70|23.32
    Europe/Sofia#Plovdiv|42.15|24.75
    Europe/Sofia#Varna|43.22|27.92
    Asia/Bahrain#Manama|26.23|50.59
    Africa/Bujumbura#Bujumbura|-3.38|29.36
    Africa/Bujumbura#Gitega|-3.43|29.92
    Africa/Porto-Novo#Porto-Novo|6.50|2.60
    Africa/Porto-Novo#Cotonou|6.37|2.42
    Atlantic/Bermuda#Hamilton|32.29|-64.78
    Asia/Brunei#Bandar Seri Begawan|4.89|114.94
    America/La_Paz#La Paz|-16.50|-68.15
    America/La_Paz#Santa Cruz de la Sierra|-17.79|-63.18
    America/La_Paz#Cochabamba|-17.39|-66.16
    America/La_Paz#Sucre|-19.03|-65.26
    America/Sao_Paulo#São Paulo|-23.55|-46.64
    America/Sao_Paulo#Rio de Janeiro|-22.91|-43.18
    America/Sao_Paulo#Brasília|-15.78|-47.93
    America/Sao_Paulo#Belo Horizonte|-19.92|-43.94
    America/Sao_Paulo#Curitiba|-25.43|-49.27
    America/Sao_Paulo#Porto Alegre|-30.03|-51.23
    America/Sao_Paulo#Campinas|-22.91|-47.06
    America/Sao_Paulo#Florianópolis|-27.60|-48.55
    America/Bahia#Salvador|-12.98|-38.49
    America/Fortaleza#Fortaleza|-3.72|-38.54
    America/Recife#Recife|-8.05|-34.88
    America/Manaus#Manaus|-3.10|-60.02
    America/Nassau#Nassau|25.06|-77.34
    Asia/Thimphu#Thimphu|27.47|89.64
    Africa/Gaborone#Gaborone|-24.65|25.91
    Europe/Minsk#Minsk|53.90|27.57
    America/Belize#Belize City|17.50|-88.20
    America/Belize#Belmopan|17.25|-88.77
    America/Toronto#Toronto|43.71|-79.40
    America/Toronto#Ottawa|45.41|-75.70
    America/Toronto#Montreal|45.51|-73.59
    America/Toronto#Hamilton|43.25|-79.85
    America/Toronto#London|42.98|-81.23
    America/Toronto#Waterloo|43.47|-80.52
    America/Vancouver#Vancouver|49.25|-123.12
    America/Vancouver#Victoria|48.44|-123.35
    America/Vancouver#Surrey|49.11|-122.83
    America/Edmonton#Calgary|51.05|-114.09
    America/Edmonton#Edmonton|53.55|-113.47
    America/Winnipeg#Winnipeg|49.88|-97.15
    America/Regina#Regina|50.45|-104.62
    America/Regina#Saskatoon|52.13|-106.67
    America/Halifax#Halifax|44.64|-63.58
    America/St_Johns#St. John's|47.56|-52.71
    Africa/Kinshasa#Kinshasa|-4.33|15.31
    Africa/Lubumbashi#Lubumbashi|-11.66|27.48
    Africa/Bangui#Bangui|4.36|18.55
    Africa/Brazzaville#Brazzaville|-4.27|15.28
    Europe/Zurich#Zurich|47.37|8.55
    Europe/Zurich#Basel|47.56|7.57
    Europe/Zurich#Bern|46.95|7.45
    Europe/Zurich#Lausanne|46.52|6.63
    Europe/Zurich#Lugano|46.01|8.96
    Africa/Abidjan#Abidjan|5.35|-4.00
    Africa/Abidjan#Yamoussoukro|6.82|-5.28
    America/Santiago#Santiago|-33.46|-70.65
    America/Santiago#Valparaíso|-33.04|-71.63
    America/Santiago#Concepción|-36.83|-73.05
    Africa/Douala#Douala|4.05|9.70
    Africa/Douala#Yaoundé|3.87|11.52
    Asia/Shanghai#Shanghai|31.22|121.46
    Asia/Shanghai#Beijing|39.91|116.40
    Asia/Shanghai#Shenzhen|22.55|114.07
    Asia/Shanghai#Guangzhou|23.12|113.25
    Asia/Shanghai#Chengdu|30.67|104.07
    Asia/Shanghai#Chongqing|29.56|106.56
    Asia/Shanghai#Hangzhou|30.29|120.16
    Asia/Shanghai#Nanjing|32.06|118.78
    Asia/Shanghai#Suzhou|31.30|120.60
    Asia/Shanghai#Tianjin|39.14|117.18
    Asia/Shanghai#Wuhan|30.58|114.27
    Asia/Shanghai#Wuxi|31.57|120.29
    Asia/Shanghai#Xi'an|34.26|108.93
    Asia/Shanghai#Xiamen|24.48|118.08
    Asia/Shanghai#Qingdao|36.06|120.38
    Asia/Shanghai#Dalian|38.91|121.60
    Asia/Shanghai#Harbin|45.75|126.65
    America/Bogota#Bogotá|4.61|-74.08
    America/Bogota#Medellín|6.25|-75.56
    America/Bogota#Cali|3.44|-76.52
    America/Bogota#Cartagena|10.40|-75.51
    America/Bogota#Barranquilla|10.97|-74.78
    America/Costa_Rica#San José|9.93|-84.08
    America/Costa_Rica#Heredia|10.00|-84.12
    America/Havana#Havana|23.13|-82.38
    Atlantic/Cape_Verde#Praia|14.93|-23.51
    Asia/Nicosia#Nicosia|35.18|33.36
    Asia/Nicosia#Limassol|34.68|33.04
    Asia/Nicosia#Larnaca|34.92|33.63
    Europe/Prague#Prague|50.09|14.42
    Europe/Prague#Brno|49.20|16.61
    Europe/Prague#Ostrava|49.83|18.28
    Europe/Berlin#Berlin|52.52|13.41
    Europe/Berlin#Munich|48.14|11.58
    Europe/Berlin#Hamburg|53.55|9.99
    Europe/Berlin#Bremen|53.08|8.81
    Europe/Berlin#Stuttgart|48.78|9.18
    Europe/Berlin#Düsseldorf|51.22|6.78
    Europe/Berlin#Dortmund|51.51|7.47
    Europe/Berlin#Essen|52.72|7.94
    Europe/Berlin#Leipzig|51.34|12.37
    Europe/Berlin#Dresden|51.05|13.74
    Europe/Berlin#Bonn|50.73|7.10
    Europe/Berlin#Mannheim|49.49|8.47
    Europe/Berlin#Karlsruhe|49.01|8.40
    Europe/Berlin#Freiburg|48.00|7.85
    Europe/Berlin#Heidelberg|49.41|8.69
    Europe/Berlin#Aachen|50.78|6.08
    Europe/Berlin#Augsburg|48.37|10.90
    Europe/Berlin#Münster|52.99|10.09
    Europe/Berlin#Bielefeld|52.03|8.53
    Europe/Berlin#Kiel|54.32|10.13
    Europe/Berlin#Lübeck|53.87|10.69
    Europe/Berlin#Mainz|49.98|8.28
    Europe/Berlin#Wiesbaden|50.08|8.25
    Europe/Berlin#Rostock|54.09|12.14
    Europe/Berlin#Regensburg|49.02|12.10
    Africa/Djibouti#Djibouti|11.59|43.15
    Europe/Copenhagen#Copenhagen|55.68|12.57
    Europe/Copenhagen#Odense|55.40|10.39
    Europe/Copenhagen#Aalborg|57.05|9.92
    America/Dominica#Roseau|15.30|-61.39
    America/Santo_Domingo#Santo Domingo|18.47|-69.89
    America/Santo_Domingo#Punta Cana|18.58|-68.40
    Africa/Algiers#Algiers|36.73|3.09
    Africa/Algiers#Oran|35.70|-0.64
    America/Guayaquil#Quito|-0.23|-78.52
    America/Guayaquil#Guayaquil|-2.20|-79.89
    America/Guayaquil#Cuenca|-2.90|-79.00
    Europe/Tallinn#Tallinn|59.44|24.75
    Europe/Tallinn#Tartu|58.38|26.73
    Africa/Cairo#Cairo|30.06|31.25
    Africa/Cairo#Alexandria|31.20|29.92
    Africa/Cairo#Giza|30.01|31.21
    Africa/Cairo#Luxor|25.70|32.64
    Africa/Asmara#Asmara|15.34|38.93
    Europe/Madrid#Madrid|40.42|-3.70
    Europe/Madrid#Barcelona|41.39|2.16
    Europe/Madrid#Valencia|39.47|-0.38
    Europe/Madrid#Bilbao|43.26|-2.93
    Europe/Madrid#Málaga|36.72|-4.42
    Europe/Madrid#Zaragoza|41.66|-0.88
    Europe/Madrid#Granada|37.19|-3.61
    Europe/Madrid#Palma|39.57|2.65
    Atlantic/Canary#Santa Cruz de Tenerife|28.47|-16.25
    Africa/Addis_Ababa#Addis Ababa|9.02|38.75
    Europe/Helsinki#Helsinki|60.17|24.94
    Europe/Helsinki#Espoo|60.21|24.65
    Europe/Helsinki#Tampere|61.50|23.79
    Europe/Helsinki#Turku|60.45|22.27
    Europe/Helsinki#Oulu|65.01|25.47
    Pacific/Fiji#Suva|-18.14|178.43
    Pacific/Fiji#Nadi|-17.80|177.42
    Europe/Paris#Paris|48.85|2.35
    Europe/Paris#Lyon|45.75|4.85
    Europe/Paris#Marseille|43.30|5.38
    Europe/Paris#Toulouse|43.60|1.44
    Europe/Paris#Nice|43.70|7.27
    Europe/Paris#Bordeaux|44.84|-0.58
    Europe/Paris#Lille|50.63|3.06
    Europe/Paris#Nantes|47.22|-1.55
    Europe/Paris#Strasbourg|48.58|7.75
    Europe/Paris#Montpellier|43.61|3.88
    Europe/Paris#Grenoble|45.18|5.71
    Europe/Paris#Rennes|48.11|-1.67
    Europe/Paris#Cannes|43.55|7.01
    Africa/Libreville#Libreville|0.39|9.45
    Europe/London#London|51.51|-0.13
    Europe/London#Manchester|53.48|-2.24
    Europe/London#Birmingham|52.48|-1.90
    Europe/London#Edinburgh|55.95|-3.20
    Europe/London#Glasgow|55.87|-4.26
    Europe/London#Liverpool|53.41|-2.98
    Europe/London#Leeds|53.80|-1.55
    Europe/London#Bristol|51.46|-2.60
    Europe/London#Cambridge|52.20|0.12
    Europe/London#Oxford|51.75|-1.26
    Europe/London#Cardiff|51.48|-3.18
    Europe/London#Belfast|54.60|-5.93
    Europe/London#Newcastle|54.22|-5.89
    Europe/London#Sheffield|53.38|-1.47
    Europe/London#Nottingham|52.95|-1.15
    Europe/London#Southampton|50.90|-1.40
    Europe/London#Brighton|50.83|-0.14
    Europe/London#Aberdeen|57.14|-2.10
    Asia/Tbilisi#Tbilisi|41.69|44.83
    Asia/Tbilisi#Batumi|41.64|41.63
    Africa/Accra#Accra|5.56|-0.20
    Africa/Accra#Kumasi|6.69|-1.62
    Europe/Gibraltar#Gibraltar|36.14|-5.35
    America/Nuuk#Nuuk|64.18|-51.72
    Africa/Banjul#Banjul|13.45|-16.58
    Africa/Conakry#Conakry|9.54|-13.68
    Africa/Malabo#Malabo|3.76|8.78
    Europe/Athens#Athens|37.98|23.73
    Europe/Athens#Thessaloniki|40.64|22.93
    America/Guatemala#Guatemala City|14.64|-90.51
    Pacific/Guam#Hagåtña|13.48|144.75
    Africa/Bissau#Bissau|11.86|-15.60
    America/Guyana#Georgetown|6.80|-58.16
    Asia/Hong_Kong#Hong Kong|22.28|114.17
    America/Tegucigalpa#Tegucigalpa|14.08|-87.21
    America/Tegucigalpa#San Pedro Sula|15.50|-88.03
    Europe/Zagreb#Zagreb|45.81|15.98
    Europe/Zagreb#Split|43.51|16.44
    Europe/Zagreb#Dubrovnik|42.64|18.11
    America/Port-au-Prince#Port-au-Prince|18.54|-72.34
    Europe/Budapest#Budapest|47.50|19.04
    Europe/Budapest#Debrecen|47.53|21.62
    Asia/Jakarta#Jakarta|-6.21|106.85
    Asia/Jakarta#Bandung|-6.92|107.61
    Asia/Jakarta#Surabaya|-4.67|105.73
    Asia/Jakarta#Yogyakarta|-7.80|110.36
    Asia/Jakarta#Medan|3.58|98.67
    Asia/Makassar#Denpasar|-8.65|115.22
    Asia/Makassar#Makassar|-5.15|119.43
    Asia/Jayapura#Jayapura|-2.53|140.72
    Europe/Dublin#Dublin|53.33|-6.25
    Europe/Dublin#Cork|51.90|-8.47
    Europe/Dublin#Galway|53.27|-9.05
    Europe/Dublin#Limerick|52.66|-8.62
    Asia/Jerusalem#Tel Aviv|32.08|34.78
    Asia/Jerusalem#Jerusalem|31.77|35.22
    Asia/Jerusalem#Haifa|32.82|34.99
    Asia/Jerusalem#Beersheba|31.25|34.79
    Asia/Jerusalem#Eilat|29.56|34.95
    Asia/Jerusalem#Netanya|32.33|34.86
    Asia/Jerusalem#Herzliya|32.17|34.83
    Asia/Jerusalem#Nazareth|32.70|35.30
    Asia/Jerusalem#Ashdod|31.79|34.65
    Asia/Jerusalem#Ra'anana|32.18|34.87
    Asia/Jerusalem#Caesarea|32.52|34.90
    Asia/Kolkata#Mumbai|19.07|72.88
    Asia/Kolkata#Delhi|28.65|77.23
    Asia/Kolkata#New Delhi|28.62|77.21
    Asia/Kolkata#Kolkata|22.56|88.36
    Asia/Kolkata#Chennai|13.09|80.28
    Asia/Kolkata#Hyderabad|17.38|78.46
    Asia/Kolkata#Pune|18.52|73.86
    Asia/Kolkata#Ahmedabad|23.03|72.59
    Asia/Kolkata#Jaipur|26.92|75.79
    Asia/Kolkata#Kochi|9.94|76.26
    Asia/Kolkata#Noida|28.58|77.33
    Asia/Kolkata#Lucknow|26.84|80.92
    Asia/Kolkata#Chandigarh|30.74|76.79
    Asia/Baghdad#Baghdad|33.34|44.40
    Asia/Baghdad#Erbil|36.19|44.01
    Asia/Tehran#Tehran|35.69|51.42
    Asia/Tehran#Mashhad|36.30|59.61
    Asia/Tehran#Isfahan|32.65|51.67
    Asia/Tehran#Shiraz|29.61|52.53
    Atlantic/Reykjavik#Reykjavik|64.14|-21.90
    Europe/Rome#Rome|41.89|12.51
    Europe/Rome#Milan|45.46|9.19
    Europe/Rome#Naples|40.85|14.27
    Europe/Rome#Turin|45.07|7.69
    Europe/Rome#Florence|43.78|11.25
    Europe/Rome#Venice|45.44|12.33
    Europe/Rome#Bologna|44.49|11.34
    Europe/Rome#Genoa|44.40|8.94
    Europe/Rome#Verona|45.44|10.99
    Europe/Rome#Palermo|38.12|13.36
    Europe/Rome#Catania|37.49|15.07
    Europe/Rome#Bari|41.12|16.87
    Europe/Rome#Pisa|43.71|10.40
    Europe/Rome#Trieste|45.65|13.78
    America/Jamaica#Kingston|18.00|-76.79
    America/Jamaica#Montego Bay|18.47|-77.92
    Asia/Amman#Amman|31.96|35.95
    Asia/Amman#Aqaba|29.53|35.01
    Asia/Tokyo#Tokyo|35.69|139.69
    Asia/Tokyo#Osaka|34.69|135.50
    Asia/Tokyo#Kyoto|35.02|135.75
    Asia/Tokyo#Yokohama|35.43|139.65
    Asia/Tokyo#Nagoya|35.18|136.91
    Asia/Tokyo#Sapporo|43.07|141.35
    Asia/Tokyo#Fukuoka|33.60|130.42
    Asia/Tokyo#Kobe|34.69|135.18
    Asia/Tokyo#Hiroshima|34.40|132.45
    Asia/Tokyo#Sendai|38.27|140.87
    Asia/Tokyo#Kumamoto|32.81|130.69
    Africa/Nairobi#Nairobi|-1.28|36.82
    Africa/Nairobi#Mombasa|-4.05|39.66
    Asia/Bishkek#Bishkek|42.87|74.59
    Asia/Phnom_Penh#Phnom Penh|11.56|104.92
    Asia/Phnom_Penh#Siem Reap|13.36|103.86
    Pacific/Tarawa#Tarawa|1.33|172.98
    Indian/Comoro#Moroni|-11.70|43.26
    America/St_Kitts#Basseterre|17.30|-62.72
    Asia/Pyongyang#Pyongyang|39.03|125.75
    Asia/Seoul#Seoul|37.57|126.98
    Asia/Seoul#Busan|35.10|129.03
    Asia/Seoul#Incheon|37.46|126.71
    Asia/Seoul#Daegu|35.87|128.59
    Asia/Seoul#Daejeon|36.35|127.38
    Asia/Seoul#Gwangju|37.41|127.26
    Asia/Seoul#Suwon|37.29|127.01
    Asia/Kuwait#Kuwait City|29.37|47.98
    America/Cayman#George Town|19.29|-81.37
    Asia/Almaty#Almaty|43.25|76.92
    Asia/Almaty#Astana|51.18|71.45
    Asia/Vientiane#Vientiane|17.97|102.60
    Asia/Vientiane#Luang Prabang|19.89|102.15
    Asia/Beirut#Beirut|33.89|35.50
    Asia/Beirut#Tripoli|34.43|35.84
    America/St_Lucia#Castries|14.00|-61.01
    Europe/Vaduz#Vaduz|47.14|9.52
    Asia/Colombo#Colombo|6.94|79.85
    Asia/Colombo#Kandy|7.29|80.63
    Africa/Monrovia#Monrovia|6.30|-10.80
    Africa/Maseru#Maseru|-29.32|27.48
    Europe/Vilnius#Vilnius|54.69|25.28
    Europe/Vilnius#Kaunas|54.90|23.91
    Europe/Luxembourg#Luxembourg|49.61|6.13
    Europe/Riga#Riga|56.95|24.11
    Africa/Tripoli#Tripoli|32.89|13.19
    Africa/Tripoli#Benghazi|32.11|20.07
    Africa/Casablanca#Casablanca|33.59|-7.61
    Africa/Casablanca#Rabat|34.01|-6.83
    Africa/Casablanca#Marrakesh|31.63|-8.00
    Africa/Casablanca#Tangier|35.77|-5.80
    Europe/Monaco#Monaco|43.74|7.42
    Europe/Chisinau#Chișinău|47.01|28.86
    Europe/Podgorica#Podgorica|42.44|19.26
    Indian/Antananarivo#Antananarivo|-18.91|47.54
    Pacific/Majuro#Majuro|7.09|171.38
    Europe/Skopje#Skopje|42.00|21.43
    Africa/Bamako#Bamako|12.61|-7.98
    Asia/Yangon#Yangon|16.81|96.16
    Asia/Yangon#Mandalay|21.97|96.08
    Asia/Macau#Macau|22.20|113.55
    Africa/Nouakchott#Nouakchott|18.09|-15.98
    Europe/Malta#Valletta|35.90|14.51
    Indian/Mauritius#Port Louis|-20.16|57.50
    Indian/Maldives#Malé|4.18|73.51
    Africa/Blantyre#Lilongwe|-13.97|33.79
    Africa/Blantyre#Blantyre|-15.78|35.01
    America/Mexico_City#Mexico City|19.43|-99.13
    America/Mexico_City#Guadalajara|20.67|-103.39
    America/Mexico_City#Puebla|19.04|-98.20
    America/Mexico_City#Querétaro|15.84|-92.76
    America/Mexico_City#Oaxaca|17.07|-96.72
    America/Monterrey#Monterrey|25.68|-100.32
    America/Cancun#Cancún|21.17|-86.85
    America/Merida#Mérida|20.98|-89.62
    America/Tijuana#Tijuana|32.50|-117.00
    Asia/Kuala_Lumpur#Kuala Lumpur|3.14|101.69
    Asia/Kuala_Lumpur#Johor Bahru|1.47|103.76
    Asia/Kuala_Lumpur#Ipoh|4.58|101.08
    Asia/Kuala_Lumpur#Malacca|2.20|102.24
    Asia/Kuching#Kuching|1.55|110.33
    Asia/Kuching#Kota Kinabalu|5.97|116.07
    Africa/Maputo#Maputo|-25.97|32.58
    Africa/Windhoek#Windhoek|-22.56|17.08
    Africa/Niamey#Niamey|13.51|2.11
    Africa/Lagos#Lagos|6.45|3.39
    Africa/Lagos#Abuja|9.06|7.50
    Africa/Lagos#Kano|12.00|8.52
    Africa/Lagos#Ibadan|7.38|3.91
    Africa/Lagos#Port Harcourt|4.78|7.01
    America/Managua#Managua|12.13|-86.25
    Europe/Amsterdam#Amsterdam|52.37|4.89
    Europe/Amsterdam#Rotterdam|51.92|4.48
    Europe/Amsterdam#The Hague|52.08|4.30
    Europe/Amsterdam#Utrecht|52.09|5.12
    Europe/Amsterdam#Eindhoven|51.44|5.48
    Europe/Amsterdam#Groningen|53.22|6.57
    Europe/Amsterdam#Maastricht|50.85|5.69
    Europe/Amsterdam#Delft|52.01|4.36
    Europe/Oslo#Oslo|59.91|10.75
    Europe/Oslo#Bergen|60.39|5.32
    Europe/Oslo#Trondheim|63.43|10.40
    Europe/Oslo#Stavanger|58.97|5.73
    Europe/Oslo#Tromsø|69.65|18.96
    Asia/Kathmandu#Kathmandu|27.70|85.32
    Asia/Kathmandu#Pokhara|28.27|83.97
    Pacific/Nauru#Yaren|-0.55|166.93
    Pacific/Auckland#Auckland|-36.85|174.76
    Pacific/Auckland#Wellington|-41.29|174.78
    Pacific/Auckland#Christchurch|-43.53|172.63
    Pacific/Auckland#Queenstown|-45.03|168.66
    Pacific/Auckland#Dunedin|-45.87|170.50
    Pacific/Auckland#Hamilton|-37.78|175.28
    Asia/Muscat#Muscat|23.58|58.41
    Asia/Muscat#Salalah|17.02|54.09
    America/Lima#Lima|-12.04|-77.03
    America/Lima#Cusco|-13.52|-71.97
    America/Lima#Arequipa|-16.40|-71.53
    Pacific/Tahiti#Papeete|-17.53|-149.57
    Pacific/Port_Moresby#Port Moresby|-9.48|147.15
    Asia/Manila#Manila|14.60|120.98
    Asia/Manila#Davao|7.07|125.61
    Asia/Manila#Quezon City|14.65|121.05
    Asia/Manila#Baguio|16.42|120.59
    Asia/Karachi#Karachi|24.86|67.01
    Asia/Karachi#Lahore|31.56|74.35
    Asia/Karachi#Islamabad|33.72|73.04
    Asia/Karachi#Rawalpindi|33.60|73.05
    Asia/Karachi#Faisalabad|31.42|73.09
    Europe/Warsaw#Warsaw|52.23|21.01
    Europe/Warsaw#Kraków|50.06|19.94
    Europe/Warsaw#Gdańsk|54.35|18.65
    Europe/Warsaw#Wrocław|51.10|17.03
    Europe/Warsaw#Poznań|52.41|16.93
    Europe/Warsaw#Łódź|51.77|19.47
    Europe/Warsaw#Katowice|50.26|19.03
    America/Puerto_Rico#San Juan|18.47|-66.11
    Asia/Hebron#Ramallah|31.90|35.20
    Asia/Hebron#Bethlehem|31.70|35.20
    Asia/Hebron#Hebron|31.53|35.09
    Asia/Gaza#Gaza|31.50|34.47
    Europe/Lisbon#Lisbon|38.72|-9.13
    Europe/Lisbon#Porto|41.15|-8.61
    Europe/Lisbon#Braga|41.55|-8.42
    Europe/Lisbon#Coimbra|40.21|-8.42
    Europe/Lisbon#Faro|37.02|-7.93
    Atlantic/Azores#Ponta Delgada|37.74|-25.67
    Atlantic/Madeira#Funchal|32.67|-16.93
    Pacific/Palau#Ngerulmud|7.50|134.62
    America/Asuncion#Asunción|-25.29|-57.65
    Asia/Qatar#Doha|25.29|51.53
    Europe/Bucharest#Bucharest|44.43|26.11
    Europe/Bucharest#Cluj-Napoca|46.77|23.60
    Europe/Bucharest#Timișoara|45.75|21.23
    Europe/Bucharest#Iași|47.17|27.60
    Europe/Bucharest#Brașov|45.65|25.61
    Europe/Belgrade#Belgrade|44.80|20.47
    Europe/Belgrade#Novi Sad|45.25|19.84
    Europe/Belgrade#Niš|43.32|21.90
    Europe/Moscow#Moscow|55.75|37.62
    Europe/Moscow#Saint Petersburg|59.94|30.31
    Europe/Moscow#Kazan|55.79|49.12
    Europe/Moscow#Sochi|43.60|39.72
    Asia/Yekaterinburg#Yekaterinburg|56.85|60.61
    Asia/Novosibirsk#Novosibirsk|55.03|82.94
    Asia/Vladivostok#Vladivostok|43.11|131.87
    Africa/Kigali#Kigali|-1.95|30.06
    Asia/Riyadh#Riyadh|24.69|46.72
    Asia/Riyadh#Jeddah|21.49|39.19
    Asia/Riyadh#Dammam|26.43|50.10
    Pacific/Guadalcanal#Honiara|-9.43|159.95
    Indian/Mahe#Victoria|-4.62|55.46
    Africa/Khartoum#Khartoum|15.55|32.53
    Europe/Stockholm#Stockholm|59.33|18.07
    Europe/Stockholm#Malmö|55.61|13.00
    Europe/Stockholm#Uppsala|59.86|17.64
    Europe/Stockholm#Lund|55.71|13.19
    Europe/Stockholm#Linköping|58.41|15.62
    Asia/Singapore#Singapore|1.29|103.85
    Europe/Ljubljana#Ljubljana|46.05|14.51
    Europe/Ljubljana#Maribor|46.55|15.65
    Europe/Bratislava#Bratislava|48.15|17.11
    Europe/Bratislava#Košice|48.71|21.26
    Africa/Freetown#Freetown|8.49|-13.24
    Europe/San_Marino#San Marino|43.94|12.45
    Africa/Dakar#Dakar|14.69|-17.44
    Africa/Mogadishu#Mogadishu|2.04|45.34
    America/Paramaribo#Paramaribo|5.87|-55.17
    Africa/Juba#Juba|4.85|31.58
    Africa/Sao_Tome#São Tomé|0.34|6.73
    America/El_Salvador#San Salvador|13.69|-89.19
    Asia/Damascus#Damascus|33.51|36.29
    Asia/Damascus#Aleppo|36.20|37.16
    Africa/Mbabane#Mbabane|-26.32|31.13
    Africa/Ndjamena#N'Djamena|12.11|15.04
    Africa/Lome#Lomé|6.13|1.22
    Asia/Bangkok#Bangkok|13.75|100.50
    Asia/Bangkok#Chiang Mai|18.79|98.98
    Asia/Bangkok#Phuket|7.89|98.40
    Asia/Bangkok#Pattaya|12.93|100.88
    Asia/Dushanbe#Dushanbe|38.54|68.78
    Asia/Dili#Dili|-8.56|125.57
    Asia/Ashgabat#Ashgabat|37.95|58.38
    Africa/Tunis#Tunis|36.82|10.17
    Africa/Tunis#Sfax|34.74|10.76
    Europe/Istanbul#Istanbul|41.01|28.95
    Europe/Istanbul#Ankara|39.92|32.85
    Europe/Istanbul#Izmir|38.41|27.14
    Europe/Istanbul#Antalya|36.91|30.70
    Europe/Istanbul#Bursa|40.20|29.06
    America/Port_of_Spain#Port of Spain|10.67|-61.52
    Pacific/Funafuti#Funafuti|-8.52|179.19
    Asia/Taipei#Taipei|25.05|121.53
    Asia/Taipei#Hsinchu|24.80|120.97
    Asia/Taipei#Taichung|24.15|120.68
    Asia/Taipei#Tainan|22.99|120.21
    Asia/Taipei#Kaohsiung|22.62|120.31
    Africa/Dar_es_Salaam#Dar es Salaam|-6.82|39.27
    Africa/Dar_es_Salaam#Dodoma|-6.17|35.74
    Africa/Dar_es_Salaam#Zanzibar|-6.16|39.20
    Europe/Kiev#Kyiv|50.45|30.52
    Europe/Kiev#Lviv|49.84|24.02
    Europe/Kiev#Odesa|46.49|30.74
    Europe/Kiev#Kharkiv|49.98|36.25
    Europe/Kiev#Dnipro|48.47|35.04
    Africa/Kampala#Kampala|0.32|32.58
    Africa/Kampala#Entebbe|0.06|32.48
    America/New_York#Boston|42.36|-71.06
    America/New_York#Washington|40.76|-74.98
    America/New_York#Philadelphia|39.95|-75.16
    America/New_York#Atlanta|45.00|-84.14
    America/New_York#Miami|25.77|-80.19
    America/New_York#Orlando|28.54|-81.38
    America/New_York#Tampa|27.95|-82.46
    America/New_York#Jacksonville|34.75|-77.43
    America/New_York#Charlotte|44.31|-73.26
    America/New_York#Raleigh|35.77|-78.64
    America/New_York#Pittsburgh|40.44|-80.00
    America/New_York#Baltimore|39.29|-76.61
    America/New_York#Buffalo|42.89|-78.88
    America/New_York#Rochester|41.73|-70.82
    America/New_York#Cleveland|41.50|-81.70
    America/New_York#Columbus|40.07|-74.72
    America/New_York#Cincinnati|39.13|-84.51
    America/New_York#Richmond|42.37|-73.37
    America/New_York#Hartford|41.76|-72.69
    America/New_York#Providence|41.82|-71.41
    America/New_York#Charleston|40.54|-74.24
    America/New_York#Savannah|32.08|-81.10
    America/New_York#Burlington|40.07|-74.86
    America/Detroit#Detroit|42.33|-83.05
    America/Detroit#Ann Arbor|42.28|-83.74
    America/Kentucky/Louisville#Louisville|38.25|-85.76
    America/Indiana/Indianapolis#Indianapolis|39.77|-86.16
    America/Chicago#Chicago|41.85|-87.65
    America/Chicago#Dallas|33.92|-84.84
    America/Chicago#Houston|37.33|-91.96
    America/Chicago#Austin|38.76|-85.81
    America/Chicago#San Antonio|28.34|-82.27
    America/Chicago#Fort Worth|32.73|-97.32
    America/Chicago#Minneapolis|44.98|-93.26
    America/Chicago#St. Louis|38.63|-90.20
    America/Chicago#Kansas City|39.10|-94.58
    America/Chicago#Milwaukee|43.04|-87.91
    America/Chicago#Madison|43.07|-89.40
    America/Chicago#Nashville|42.60|-85.09
    America/Chicago#Memphis|40.46|-92.17
    America/Chicago#New Orleans|29.95|-90.08
    America/Chicago#Oklahoma City|35.47|-97.52
    America/Chicago#Omaha|41.26|-95.94
    America/Chicago#Birmingham|42.55|-83.21
    America/Chicago#Des Moines|41.60|-93.61
    America/Denver#Denver|39.74|-104.98
    America/Denver#Boulder|40.01|-105.27
    America/Denver#Colorado Springs|38.83|-104.82
    America/Denver#Salt Lake City|40.76|-111.89
    America/Denver#Albuquerque|35.08|-106.65
    America/Denver#Santa Fe|35.69|-105.94
    America/Denver#El Paso|31.76|-106.49
    America/Boise#Boise|43.61|-116.20
    America/Phoenix#Phoenix|33.45|-112.07
    America/Phoenix#Tucson|32.22|-110.93
    America/Phoenix#Scottsdale|33.51|-111.90
    America/Los_Angeles#Los Angeles|34.05|-118.24
    America/Los_Angeles#San Francisco|37.77|-122.42
    America/Los_Angeles#San Diego|32.72|-117.16
    America/Los_Angeles#San Jose|37.34|-121.89
    America/Los_Angeles#Seattle|47.61|-122.33
    America/Los_Angeles#Portland|45.52|-122.68
    America/Los_Angeles#Las Vegas|36.17|-115.14
    America/Los_Angeles#Sacramento|38.58|-121.49
    America/Los_Angeles#Oakland|37.80|-122.27
    America/Los_Angeles#Palo Alto|37.44|-122.14
    America/Los_Angeles#Irvine|33.67|-117.82
    America/Los_Angeles#Spokane|47.66|-117.43
    America/Los_Angeles#Reno|39.53|-119.81
    America/Anchorage#Anchorage|61.22|-149.90
    America/Anchorage#Fairbanks|64.84|-147.72
    Pacific/Honolulu#Honolulu|21.31|-157.86
    America/Montevideo#Montevideo|-34.90|-56.19
    America/Montevideo#Punta del Este|-34.95|-54.93
    Asia/Tashkent#Tashkent|41.26|69.22
    Asia/Samarkand#Samarkand|39.65|66.96
    Europe/Vatican#Vatican City|41.90|12.45
    America/St_Vincent#Kingstown|13.16|-61.23
    America/Caracas#Caracas|10.49|-66.88
    America/Caracas#Maracaibo|10.67|-71.61
    Asia/Ho_Chi_Minh#Ho Chi Minh City|10.82|106.63
    Asia/Ho_Chi_Minh#Da Nang|16.07|108.22
    Asia/Bangkok#Hanoi|21.03|105.85
    Pacific/Apia#Apia|-13.83|-171.77
    Europe/Belgrade#Pristina|42.67|21.17
    Asia/Aden#Sanaa|15.35|44.21
    Asia/Aden#Aden|12.78|45.04
    Africa/Johannesburg#Johannesburg|-26.20|28.04
    Africa/Johannesburg#Cape Town|-33.93|18.42
    Africa/Johannesburg#Durban|-29.86|31.03
    Africa/Johannesburg#Pretoria|-25.74|28.19
    Africa/Lusaka#Lusaka|-15.41|28.29
    Africa/Harare#Harare|-17.83|31.05
    Africa/Harare#Bulawayo|-20.15|28.58
    Asia/Dubai#Al Ain|24.19|55.76
    America/Antigua#St. John's|17.12|-61.85
    Asia/Dhaka#Chittagong|22.34|91.83
    Europe/Brussels#Antwerp|51.22|4.40
    Europe/Brussels#Ghent|51.05|3.72
    Europe/Brussels#Bruges|51.21|3.22
    America/Toronto#Quebec City|46.81|-71.21
    Europe/Zurich#Geneva|46.20|6.14
    Europe/Zurich#Lucerne|47.05|8.31
    Europe/Prague#Plzeň|49.75|13.38
    Europe/Berlin#Cologne|50.94|6.96
    Europe/Berlin#Frankfurt|50.11|8.68
    Europe/Berlin#Hanover|52.37|9.73
    Europe/Berlin#Nuremberg|49.45|11.08
    Europe/Copenhagen#Aarhus|56.16|10.20
    Europe/Madrid#Seville|37.39|-5.98
    Atlantic/Canary#Las Palmas|28.12|-15.43
    Pacific/Pohnpei#Palikir|6.92|158.16
    America/Grenada#St. George's|12.05|-61.75
    Europe/Athens#Patras|38.25|21.73
    Europe/Athens#Heraklion|35.34|25.13
    Asia/Makassar#Bali|-8.65|115.22
    Asia/Jerusalem#Rishon LeZion|31.97|34.79
    Asia/Jerusalem#Petah Tikva|32.09|34.89
    Asia/Jerusalem#Yokneam|32.66|35.11
    Asia/Kolkata#Bangalore|12.97|77.59
    Asia/Kolkata#Gurgaon|28.46|77.03
    Asia/Kolkata#Goa|15.50|73.83
    Asia/Baghdad#Basra|30.51|47.78
    Africa/Casablanca#Fez|34.03|-5.00
    Asia/Yangon#Naypyidaw|19.76|96.08
    Asia/Ulaanbaatar#Ulaanbaatar|47.89|106.91
    Asia/Kuala_Lumpur#Penang|5.41|100.33
    America/Panama#Panama City|8.98|-79.52
    Asia/Manila#Cebu|10.32|123.89
    Asia/Riyadh#Mecca|21.39|39.86
    Asia/Riyadh#Medina|24.47|39.61
    Europe/Stockholm#Gothenburg|57.71|11.97
    Pacific/Tongatapu#Nukuʻalofa|-21.14|-175.20
    America/New_York#New York|40.71|-74.01
    America/New_York#Portland (Maine)|43.66|-70.26
    Pacific/Efate#Port Vila|-17.73|168.32
    """

    /// Time zone | latitude | longitude of the zone's main city. Used for any
    /// city not listed above.
    private static let zoneLines = """
    Africa/Abidjan|5.32|-4.03
    Africa/Accra|5.55|-0.22
    Africa/Addis_Ababa|9.03|38.70
    Africa/Algiers|36.78|3.05
    Africa/Asmara|15.33|38.88
    Africa/Bamako|12.65|-8.00
    Africa/Bangui|4.37|18.58
    Africa/Banjul|13.47|-16.65
    Africa/Bissau|11.85|-15.58
    Africa/Blantyre|-15.78|35.00
    Africa/Brazzaville|-4.27|15.28
    Africa/Bujumbura|-3.38|29.37
    Africa/Cairo|30.05|31.25
    Africa/Casablanca|33.65|-7.58
    Africa/Ceuta|35.88|-5.32
    Africa/Conakry|9.52|-13.72
    Africa/Dakar|14.67|-17.43
    Africa/Dar_es_Salaam|-6.80|39.28
    Africa/Djibouti|11.60|43.15
    Africa/Douala|4.05|9.70
    Africa/El_Aaiun|27.15|-13.20
    Africa/Freetown|8.50|-13.25
    Africa/Gaborone|-24.65|25.92
    Africa/Harare|-17.83|31.05
    Africa/Johannesburg|-26.25|28.00
    Africa/Juba|4.85|31.62
    Africa/Kampala|0.32|32.42
    Africa/Khartoum|15.60|32.53
    Africa/Kigali|-1.95|30.07
    Africa/Kinshasa|-4.30|15.30
    Africa/Lagos|6.45|3.40
    Africa/Libreville|0.38|9.45
    Africa/Lome|6.13|1.22
    Africa/Luanda|-8.80|13.23
    Africa/Lubumbashi|-11.67|27.47
    Africa/Lusaka|-15.42|28.28
    Africa/Malabo|3.75|8.78
    Africa/Maputo|-25.97|32.58
    Africa/Maseru|-29.47|27.50
    Africa/Mbabane|-26.30|31.10
    Africa/Mogadishu|2.07|45.37
    Africa/Monrovia|6.30|-10.78
    Africa/Nairobi|-1.28|36.82
    Africa/Ndjamena|12.12|15.05
    Africa/Niamey|13.52|2.12
    Africa/Nouakchott|18.10|-15.95
    Africa/Ouagadougou|12.37|-1.52
    Africa/Porto-Novo|6.48|2.62
    Africa/Sao_Tome|0.33|6.73
    Africa/Tripoli|32.90|13.18
    Africa/Tunis|36.80|10.18
    Africa/Windhoek|-22.57|17.10
    America/Adak|51.88|-176.66
    America/Anchorage|61.22|-149.90
    America/Anguilla|18.20|-63.07
    America/Antigua|17.05|-61.80
    America/Araguaina|-7.20|-48.20
    America/Argentina/Buenos_Aires|-34.60|-58.45
    America/Argentina/Catamarca|-28.47|-65.78
    America/Argentina/Cordoba|-31.40|-64.18
    America/Argentina/Jujuy|-24.18|-65.30
    America/Argentina/La_Rioja|-29.43|-66.85
    America/Argentina/Mendoza|-32.88|-68.82
    America/Argentina/Rio_Gallegos|-51.63|-69.22
    America/Argentina/Salta|-24.78|-65.42
    America/Argentina/San_Juan|-31.53|-68.52
    America/Argentina/San_Luis|-33.32|-66.35
    America/Argentina/Tucuman|-26.82|-65.22
    America/Argentina/Ushuaia|-54.80|-68.30
    America/Aruba|12.50|-69.97
    America/Asuncion|-25.27|-57.67
    America/Atikokan|48.76|-91.62
    America/Bahia|-12.98|-38.52
    America/Bahia_Banderas|20.80|-105.25
    America/Barbados|13.10|-59.62
    America/Belem|-1.45|-48.48
    America/Belize|17.50|-88.20
    America/Blanc-Sablon|51.42|-57.12
    America/Boa_Vista|2.82|-60.67
    America/Bogota|4.60|-74.08
    America/Boise|43.61|-116.20
    America/Cambridge_Bay|69.11|-105.05
    America/Campo_Grande|-20.45|-54.62
    America/Cancun|21.08|-86.77
    America/Caracas|10.50|-66.93
    America/Cayenne|4.93|-52.33
    America/Cayman|19.30|-81.38
    America/Chicago|41.85|-87.65
    America/Chihuahua|28.63|-106.08
    America/Ciudad_Juarez|31.73|-106.48
    America/Costa_Rica|9.93|-84.08
    America/Coyhaique|-45.57|-72.07
    America/Creston|49.10|-116.52
    America/Cuiaba|-15.58|-56.08
    America/Curacao|12.18|-69.00
    America/Danmarkshavn|76.77|-18.67
    America/Dawson|64.07|-139.42
    America/Dawson_Creek|55.77|-120.23
    America/Denver|39.74|-104.98
    America/Detroit|42.33|-83.05
    America/Dominica|15.30|-61.40
    America/Edmonton|53.55|-113.47
    America/Eirunepe|-6.67|-69.87
    America/El_Salvador|13.70|-89.20
    America/Fort_Nelson|58.80|-122.70
    America/Fortaleza|-3.72|-38.50
    America/Glace_Bay|46.20|-59.95
    America/Goose_Bay|53.33|-60.42
    America/Grand_Turk|21.47|-71.13
    America/Grenada|12.05|-61.75
    America/Guadeloupe|16.23|-61.53
    America/Guatemala|14.63|-90.52
    America/Guayaquil|-2.17|-79.83
    America/Guyana|6.80|-58.17
    America/Halifax|44.65|-63.60
    America/Havana|23.13|-82.37
    America/Hermosillo|29.07|-110.97
    America/Indiana/Indianapolis|39.77|-86.16
    America/Indiana/Knox|41.30|-86.63
    America/Indiana/Marengo|38.38|-86.34
    America/Indiana/Petersburg|38.49|-87.28
    America/Indiana/Tell_City|37.95|-86.76
    America/Indiana/Vevay|38.75|-85.07
    America/Indiana/Vincennes|38.68|-87.53
    America/Indiana/Winamac|41.05|-86.60
    America/Inuvik|68.35|-133.72
    America/Iqaluit|63.73|-68.47
    America/Jamaica|17.97|-76.79
    America/Juneau|58.30|-134.42
    America/Kentucky/Louisville|38.25|-85.76
    America/Kentucky/Monticello|36.83|-84.85
    America/Kralendijk|12.15|-68.28
    America/La_Paz|-16.50|-68.15
    America/Lima|-12.05|-77.05
    America/Los_Angeles|34.05|-118.24
    America/Lower_Princes|18.05|-63.05
    America/Maceio|-9.67|-35.72
    America/Managua|12.15|-86.28
    America/Manaus|-3.13|-60.02
    America/Marigot|18.07|-63.08
    America/Martinique|14.60|-61.08
    America/Matamoros|25.83|-97.50
    America/Mazatlan|23.22|-106.42
    America/Menominee|45.11|-87.61
    America/Merida|20.97|-89.62
    America/Metlakatla|55.13|-131.58
    America/Mexico_City|19.40|-99.15
    America/Miquelon|47.05|-56.33
    America/Moncton|46.10|-64.78
    America/Monterrey|25.67|-100.32
    America/Montevideo|-34.91|-56.21
    America/Montserrat|16.72|-62.22
    America/Nassau|25.08|-77.35
    America/New_York|40.71|-74.01
    America/Nome|64.50|-165.41
    America/Noronha|-3.85|-32.42
    America/North_Dakota/Beulah|47.26|-101.78
    America/North_Dakota/Center|47.12|-101.30
    America/North_Dakota/New_Salem|46.84|-101.41
    America/Nuuk|64.18|-51.73
    America/Ojinaga|29.57|-104.42
    America/Panama|8.97|-79.53
    America/Paramaribo|5.83|-55.17
    America/Phoenix|33.45|-112.07
    America/Port-au-Prince|18.53|-72.33
    America/Port_of_Spain|10.65|-61.52
    America/Porto_Velho|-8.77|-63.90
    America/Puerto_Rico|18.47|-66.11
    America/Punta_Arenas|-53.15|-70.92
    America/Rankin_Inlet|62.82|-92.08
    America/Recife|-8.05|-34.90
    America/Regina|50.40|-104.65
    America/Resolute|74.70|-94.83
    America/Rio_Branco|-9.97|-67.80
    America/Santarem|-2.43|-54.87
    America/Santiago|-33.45|-70.67
    America/Santo_Domingo|18.47|-69.90
    America/Sao_Paulo|-23.53|-46.62
    America/Scoresbysund|70.48|-21.97
    America/Sitka|57.18|-135.30
    America/St_Barthelemy|17.88|-62.85
    America/St_Johns|47.57|-52.72
    America/St_Kitts|17.30|-62.72
    America/St_Lucia|14.02|-61.00
    America/St_Thomas|18.35|-64.93
    America/St_Vincent|13.15|-61.23
    America/Swift_Current|50.28|-107.83
    America/Tegucigalpa|14.10|-87.22
    America/Thule|76.57|-68.78
    America/Tijuana|32.53|-117.02
    America/Toronto|43.65|-79.38
    America/Tortola|18.45|-64.62
    America/Vancouver|49.27|-123.12
    America/Whitehorse|60.72|-135.05
    America/Winnipeg|49.88|-97.15
    America/Yakutat|59.55|-139.73
    Antarctica/Casey|-66.28|110.52
    Antarctica/Davis|-68.58|77.97
    Antarctica/DumontDUrville|-66.67|140.02
    Antarctica/Macquarie|-54.50|158.95
    Antarctica/Mawson|-67.60|62.88
    Antarctica/McMurdo|-77.83|166.60
    Antarctica/Palmer|-64.80|-64.10
    Antarctica/Rothera|-67.57|-68.13
    Antarctica/Syowa|-69.01|39.59
    Antarctica/Troll|-72.01|2.53
    Antarctica/Vostok|-78.40|106.90
    Arctic/Longyearbyen|78.00|16.00
    Asia/Aden|12.75|45.20
    Asia/Almaty|43.25|76.95
    Asia/Amman|31.95|35.93
    Asia/Anadyr|64.75|177.48
    Asia/Aqtau|44.52|50.27
    Asia/Aqtobe|50.28|57.17
    Asia/Ashgabat|37.95|58.38
    Asia/Atyrau|47.12|51.93
    Asia/Baghdad|33.35|44.42
    Asia/Bahrain|26.38|50.58
    Asia/Baku|40.38|49.85
    Asia/Bangkok|13.75|100.52
    Asia/Barnaul|53.37|83.75
    Asia/Beirut|33.88|35.50
    Asia/Bishkek|42.90|74.60
    Asia/Brunei|4.93|114.92
    Asia/Chita|52.05|113.47
    Asia/Colombo|6.93|79.85
    Asia/Damascus|33.50|36.30
    Asia/Dhaka|23.72|90.42
    Asia/Dili|-8.55|125.58
    Asia/Dubai|25.30|55.30
    Asia/Dushanbe|38.58|68.80
    Asia/Famagusta|35.12|33.95
    Asia/Gaza|31.50|34.47
    Asia/Hebron|31.53|35.09
    Asia/Ho_Chi_Minh|10.75|106.67
    Asia/Hong_Kong|22.28|114.15
    Asia/Hovd|48.02|91.65
    Asia/Irkutsk|52.27|104.33
    Asia/Jakarta|-6.17|106.80
    Asia/Jayapura|-2.53|140.70
    Asia/Jerusalem|31.78|35.22
    Asia/Kabul|34.52|69.20
    Asia/Kamchatka|53.02|158.65
    Asia/Karachi|24.87|67.05
    Asia/Kathmandu|27.72|85.32
    Asia/Khandyga|62.66|135.55
    Asia/Kolkata|22.53|88.37
    Asia/Krasnoyarsk|56.02|92.83
    Asia/Kuala_Lumpur|3.17|101.70
    Asia/Kuching|1.55|110.33
    Asia/Kuwait|29.33|47.98
    Asia/Macau|22.20|113.54
    Asia/Magadan|59.57|150.80
    Asia/Makassar|-5.12|119.40
    Asia/Manila|14.59|120.97
    Asia/Muscat|23.60|58.58
    Asia/Nicosia|35.17|33.37
    Asia/Novokuznetsk|53.75|87.12
    Asia/Novosibirsk|55.03|82.92
    Asia/Omsk|55.00|73.40
    Asia/Oral|51.22|51.35
    Asia/Phnom_Penh|11.55|104.92
    Asia/Pontianak|-0.03|109.33
    Asia/Pyongyang|39.02|125.75
    Asia/Qatar|25.28|51.53
    Asia/Qostanay|53.20|63.62
    Asia/Qyzylorda|44.80|65.47
    Asia/Riyadh|24.63|46.72
    Asia/Sakhalin|46.97|142.70
    Asia/Samarkand|39.67|66.80
    Asia/Seoul|37.55|126.97
    Asia/Shanghai|31.23|121.47
    Asia/Singapore|1.28|103.85
    Asia/Srednekolymsk|67.47|153.72
    Asia/Taipei|25.05|121.50
    Asia/Tashkent|41.33|69.30
    Asia/Tbilisi|41.72|44.82
    Asia/Tehran|35.67|51.43
    Asia/Thimphu|27.47|89.65
    Asia/Tokyo|35.65|139.74
    Asia/Tomsk|56.50|84.97
    Asia/Ulaanbaatar|47.92|106.88
    Asia/Urumqi|43.80|87.58
    Asia/Ust-Nera|64.56|143.23
    Asia/Vientiane|17.97|102.60
    Asia/Vladivostok|43.17|131.93
    Asia/Yakutsk|62.00|129.67
    Asia/Yangon|16.78|96.17
    Asia/Yekaterinburg|56.85|60.60
    Asia/Yerevan|40.18|44.50
    Atlantic/Azores|37.73|-25.67
    Atlantic/Bermuda|32.28|-64.77
    Atlantic/Canary|28.10|-15.40
    Atlantic/Cape_Verde|14.92|-23.52
    Atlantic/Faroe|62.02|-6.77
    Atlantic/Madeira|32.63|-16.90
    Atlantic/Reykjavik|64.15|-21.85
    Atlantic/South_Georgia|-54.27|-36.53
    Atlantic/St_Helena|-15.92|-5.70
    Atlantic/Stanley|-51.70|-57.85
    Australia/Adelaide|-34.92|138.58
    Australia/Brisbane|-27.47|153.03
    Australia/Broken_Hill|-31.95|141.45
    Australia/Darwin|-12.47|130.83
    Australia/Eucla|-31.72|128.87
    Australia/Hobart|-42.88|147.32
    Australia/Lindeman|-20.27|149.00
    Australia/Lord_Howe|-31.55|159.08
    Australia/Melbourne|-37.82|144.97
    Australia/Perth|-31.95|115.85
    Australia/Sydney|-33.87|151.22
    Europe/Amsterdam|52.37|4.90
    Europe/Andorra|42.50|1.52
    Europe/Astrakhan|46.35|48.05
    Europe/Athens|37.97|23.72
    Europe/Belgrade|44.83|20.50
    Europe/Berlin|52.50|13.37
    Europe/Bratislava|48.15|17.12
    Europe/Brussels|50.83|4.33
    Europe/Bucharest|44.43|26.10
    Europe/Budapest|47.50|19.08
    Europe/Busingen|47.70|8.68
    Europe/Chisinau|47.00|28.83
    Europe/Copenhagen|55.67|12.58
    Europe/Dublin|53.33|-6.25
    Europe/Gibraltar|36.13|-5.35
    Europe/Guernsey|49.45|-2.54
    Europe/Helsinki|60.17|24.97
    Europe/Isle_of_Man|54.15|-4.47
    Europe/Istanbul|41.02|28.97
    Europe/Jersey|49.18|-2.11
    Europe/Kaliningrad|54.72|20.50
    Europe/Kirov|58.60|49.65
    Europe/Kyiv|50.43|30.52
    Europe/Lisbon|38.72|-9.13
    Europe/Ljubljana|46.05|14.52
    Europe/London|51.51|-0.13
    Europe/Luxembourg|49.60|6.15
    Europe/Madrid|40.40|-3.68
    Europe/Malta|35.90|14.52
    Europe/Mariehamn|60.10|19.95
    Europe/Minsk|53.90|27.57
    Europe/Monaco|43.70|7.38
    Europe/Moscow|55.76|37.62
    Europe/Oslo|59.92|10.75
    Europe/Paris|48.87|2.33
    Europe/Podgorica|42.43|19.27
    Europe/Prague|50.08|14.43
    Europe/Riga|56.95|24.10
    Europe/Rome|41.90|12.48
    Europe/Samara|53.20|50.15
    Europe/San_Marino|43.92|12.47
    Europe/Sarajevo|43.87|18.42
    Europe/Saratov|51.57|46.03
    Europe/Simferopol|44.95|34.10
    Europe/Skopje|41.98|21.43
    Europe/Sofia|42.68|23.32
    Europe/Stockholm|59.33|18.05
    Europe/Tallinn|59.42|24.75
    Europe/Tirane|41.33|19.83
    Europe/Ulyanovsk|54.33|48.40
    Europe/Vaduz|47.15|9.52
    Europe/Vatican|41.90|12.45
    Europe/Vienna|48.22|16.33
    Europe/Vilnius|54.68|25.32
    Europe/Volgograd|48.73|44.42
    Europe/Warsaw|52.25|21.00
    Europe/Zagreb|45.80|15.97
    Europe/Zurich|47.38|8.53
    Indian/Antananarivo|-18.92|47.52
    Indian/Chagos|-7.33|72.42
    Indian/Christmas|-10.42|105.72
    Indian/Cocos|-12.17|96.92
    Indian/Comoro|-11.68|43.27
    Indian/Kerguelen|-49.35|70.22
    Indian/Mahe|-4.67|55.47
    Indian/Maldives|4.17|73.50
    Indian/Mauritius|-20.17|57.50
    Indian/Mayotte|-12.78|45.23
    Indian/Reunion|-20.87|55.47
    Pacific/Apia|-13.83|-171.73
    Pacific/Auckland|-36.87|174.77
    Pacific/Bougainville|-6.22|155.57
    Pacific/Chatham|-43.95|-176.55
    Pacific/Chuuk|7.42|151.78
    Pacific/Easter|-27.15|-109.43
    Pacific/Efate|-17.67|168.42
    Pacific/Fakaofo|-9.37|-171.23
    Pacific/Fiji|-18.13|178.42
    Pacific/Funafuti|-8.52|179.22
    Pacific/Galapagos|-0.90|-89.60
    Pacific/Gambier|-23.13|-134.95
    Pacific/Guadalcanal|-9.53|160.20
    Pacific/Guam|13.47|144.75
    Pacific/Honolulu|21.31|-157.86
    Pacific/Kanton|-2.78|-171.72
    Pacific/Kiritimati|1.87|-157.33
    Pacific/Kosrae|5.32|162.98
    Pacific/Kwajalein|9.08|167.33
    Pacific/Majuro|7.15|171.20
    Pacific/Marquesas|-9.00|-139.50
    Pacific/Midway|28.22|-177.37
    Pacific/Nauru|-0.52|166.92
    Pacific/Niue|-19.02|-169.92
    Pacific/Norfolk|-29.05|167.97
    Pacific/Noumea|-22.27|166.45
    Pacific/Pago_Pago|-14.27|-170.70
    Pacific/Palau|7.33|134.48
    Pacific/Pitcairn|-25.07|-130.08
    Pacific/Pohnpei|6.97|158.22
    Pacific/Port_Moresby|-9.50|147.17
    Pacific/Rarotonga|-21.23|-159.77
    Pacific/Saipan|15.20|145.75
    Pacific/Tahiti|-17.53|-149.57
    Pacific/Tarawa|1.42|173.00
    Pacific/Tongatapu|-21.13|-175.20
    Pacific/Wake|19.28|166.62
    Pacific/Wallis|-13.30|-176.17
    """

    private static func table(_ text: String) -> [String: (Double, Double)] {
        var result: [String: (Double, Double)] = [:]
        for line in text.split(separator: "\n") {
            let parts = line.split(separator: "|")
            guard parts.count == 3, let lat = Double(parts[1]), let lon = Double(parts[2]) else { continue }
            result[String(parts[0])] = (lat, lon)
        }
        return result
    }

    private static let cities = table(cityLines)
    private static let zones = table(zoneLines)

    /// The city's own position, else its time zone's, else a guess from the
    /// zone's offset (15° of longitude per hour).
    static func coordinate(for city: CityEntity) -> (latitude: Double, longitude: Double) {
        if let c = cities[city.id] ?? zones[city.timeZoneID] { return c }
        return (city.timeZoneID.hasPrefix("Australia/") ? -30 : 30,
                Double(city.timeZone.secondsFromGMT()) / 240)
    }
}
