import { router } from '@kit.ArkUI';
@Entry
@Component
struct AddCity{
  @State Allprovince:Array<string> = ["北京市","天津市","河北省","山西省","内蒙古自治区","辽宁省","吉林省","黑龙江省","上海市","江苏省","浙江省","安徽省","福建省","江西省","山东省","河南省","湖北省","湖南省","广东省","广西壮族自治区","海南省","重庆市","四川省","贵州省","云南省","西藏自治区","陕西省","甘肃省","青海省","宁夏回族自治区","新疆维吾尔自治区","香港特别行政区","澳门特别行政区"]
  @State Beijing:Array<string>=["北京市"]
  @State BeijingCode:Array<number>=[110000]
  @State Tianjing:Array<string>=["天津市"]
  @State TianjingCode:Array<number>=[120000]
  @State Hebei:Array<string>=["石家庄市","唐山市","秦皇岛市","邯郸市","邢台市","保定市","张家口市","承德市","沧州市","廊坊市","衡水市"]
  @State HebeiCode:Array<number>=[130100,130200,130300,130400,130500,130600,130700,130800,130900,131000,131100]
  @State Sanxi:Array<string>=["太原市","大同市","阳泉市","长治市","晋城市","朔州市","晋中市","运城市","忻州市","临汾市","吕梁市"]
  @State SanxiCode:Array<number> = [140100,140200,140300,140400,140500,140600,140700,140800,140900,141000,141100]
  @State Neimengu:Array<string>=["呼和浩特市","包头市","乌海市","赤峰市","通辽市","鄂尔多斯市","呼伦贝尔市","巴彦淖尔市","乌兰察布市","兴安盟","锡林郭勒盟","阿拉善盟"]
  @State NeimenguCode:Array<number>=[150100,150200,150300,150400,150500,150600,150700,150800,150900,152200,152500,152900]
  @State Liaonin:Array<string>=["沈阳市", "大连市", "鞍山市", "抚顺市", "本溪市", "丹东市", "锦州市", "营口市", "阜新市", "辽阳市", "盘锦市", "铁岭市", "朝阳市", "葫芦岛市"]
  @State LiaoninCode:Array<number>=[210100,210200,210300,210400,210500,210600,210700,210800,210900,211000,211100,211200,211300,211400]
  @State Jilin:Array<string>=["长春市", "吉林市", "四平市", "辽源市", "通化市", "白山市", "松原市", "白城市", "延边朝鲜族自治州"]
  @State JilinCode:Array<number>=[220100,220200,220300,220400,220500,220600,220700,220800,222400]
  @State Heilongjiang:Array<string>=["哈尔滨市", "齐齐哈尔市", "鸡西市", "鹤岗市", "双鸭山市", "大庆市", "伊春市", "佳木斯市", "七台河市", "牡丹江市", "黑河市", "绥化市", "大兴安岭地区"]
  @State HeilongjiangCode:Array<number>=[230100,230200,230300,230400,230500,230600,230700,230800,230900,231000,231100,231200,232700]
  @State Shanghai:Array<string>=["上海市"]
  @State ShanghaiCode:Array<number>=[310000]
  @State Jiangsu:Array<string>=["南京市", "无锡市", "徐州市", "常州市", "苏州市", "南通市", "连云港市", "淮安市", "盐城市", "扬州市", "镇江市", "泰州市", "宿迁市"]
  @State JiangsuCode:Array<number>=[320100,320200,320300,320400,320500,320600,320700,320800,320900,321000,321100,321200,321300]
  @State Zhejiang:Array<string>=["杭州市", "宁波市", "温州市", "嘉兴市", "湖州市", "绍兴市", "金华市", "衢州市", "舟山市", "台州市", "丽水市"]
  @State ZhejiangCode:Array<number>=[330100,330200,330300,330400,330500,330600,330700,330800,330900,331000,331100]
  @State Anhui:Array<string>=["合肥市", "芜湖市", "蚌埠市", "淮南市", "马鞍山市", "淮北市", "铜陵市", "安庆市", "黄山市", "滁州市", "阜阳市", "宿州市", "六安市", "亳州市", "池州市", "宣城市"]
  @State AnhuiCode:Array<number>=[340100,340200,340300,340400,340500,340600,340700,340800,341000,341000,341100,341200,341300,341500,341600,341700,341800]
  @State Fujian:Array<string>=["福州市", "厦门市", "莆田市", "三明市", "泉州市", "漳州市", "南平市", "龙岩市", "宁德市"]
  @State FujianCode:Array<number>=[350100,350200,350300,350400,350500,350600,350700,350800,350900]
  @State Jiangxi:Array<string>=["南昌市", "景德镇市", "萍乡市", "九江市", "新余市", "鹰潭市", "赣州市", "吉安市", "宜春市", "抚州市", "上饶市"]
  @State JiangxiCode:Array<number>=[360100,360200,360300,360400,360500,360600,360700,360800,360900,361000,361100]
  @State Shangdong:Array<string>=["济南市", "青岛市", "淄博市", "枣庄市", "东营市", "烟台市", "潍坊市", "济宁市", "泰安市", "威海市", "日照市", "临沂市", "德州市", "聊城市", "滨州市", "菏泽市"]
  @State ShangdongCode:Array<number>=[370100,370200,370300,370400,370500,370600,370700,370800,370900,371000,371100,371300,371400,371500,371600,371700]
  @State Henan:Array<string>=["郑州市", "开封市", "洛阳市", "平顶山市", "安阳市", "鹤壁市", "新乡市", "焦作市", "濮阳市", "许昌市", "漯河市", "三门峡市", "南阳市", "商丘市", "信阳市", "周口市", "驻马店市"]
  @State HenanCode:Array<number>=[410100,410200,410300,410400,410500,410600,410700,410800,410900,411000,411100,411200,411300,411400,411500,411600,411700]
  @State Hubei:Array<string>=["武汉市", "黄石市", "十堰市", "宜昌市", "襄阳市", "鄂州市", "荆门市", "孝感市", "荆州市", "黄冈市", "咸宁市", "随州市", "恩施土家族苗族自治州"]
  @State HubeiCode:Array<number>=[420100,420200,420300,420500,420600,420700,420800,420900,421000,421100,421200,421300,422800]
  @State Hunan:Array<string>=["长沙市", "株洲市", "湘潭市", "衡阳市", "邵阳市", "岳阳市", "常德市", "张家界市", "益阳市", "郴州市", "永州市", "怀化市", "娄底市","湘西土家族苗族自治州"]
  @State HunanCode:Array<number>=[430100,430200,430300,430400,430500,430600,430700,430800,430900,431000,431100,431200,431300,433100]
  @State Guangdong:Array<string>=["广州市", "韶关市", "深圳市", "珠海市", "汕头市", "佛山市", "江门市", "湛江市", "茂名市", "肇庆市", "惠州市", "梅州市", "汕尾市", "河源市", "阳江市", "清远市", "东莞市", "中山市", "潮州市", "揭阳市", "云浮市"]
  @State GuangdongCode:Array<number>=[440100,440200,440300,440400,440500,440600,440700,440800,440900,441200,441300,441400,441500,441600,441700,441800,441900,442000,445100,445200,445300]
  @State Guangxi:Array<string>=["南宁市", "柳州市", "桂林市", "梧州市", "北海市", "防城港市", "钦州市", "贵港市", "玉林市", "百色市", "贺州市", "河池市", "来宾市", "崇左市"]
  @State GuangxiCode:Array<number>=[450100,450200,450300,450400,450500,450600,450700,450800,450900,451000,451100,451200,451300,451400]
  @State Hainan:Array<string>=["海口市", "三亚市", "三沙市","儋州市"]
  @State HainanCode:Array<number>=[460100,460200,460300,460400]
  @State Chongqi:Array<string>=["重庆市"]
  @State ChongqiCode:Array<number>=[500000]
  @State Sichuan:Array<string>=["成都市", "自贡市", "攀枝花市", "泸州市", "德阳市", "绵阳市", "广元市", "遂宁市", "内江市", "乐山市", "南充市", "眉山市", "宜宾市", "广安市", "达州市", "雅安市", "巴中市", "资阳市", "阿坝藏族羌族自治州", "甘孜藏族自治州", "凉山彝族自治州"]
  @State SichuanCode:Array<number>=[510100,510300,510400,510500,510600,510700,510800,510900,511000,511100,511300,511400,511500,511600,511700,511800,511900,512000,513200,513300,513400]
  @State Guizhou:Array<string>=["贵阳市", "六盘水市", "遵义市", "安顺市", "毕节市", "铜仁市", "黔西南布依族苗族自治州", "黔东南苗族侗族自治州", "黔南布依族苗族自治州"]
  @State GuizhouCode:Array<number>=[520100,520200,520300,520400,520500,520600,522300,522600,522700]
  @State Yunnan:Array<string>=["昆明市", "曲靖市", "玉溪市", "保山市", "昭通市", "丽江市", "普洱市", "临沧市", "楚雄彝族自治州", "红河哈尼族彝族自治州", "文山壮族苗族自治州", "西双版纳傣族自治州", "大理白族自治州", "德宏傣族景颇族自治州", "怒江傈僳族自治州", "迪庆藏族自治州"]
  @State YunnanCode:Array<number>=[530100,530300,530400,530500,530600,530700,530800,530900,532300,532500,532600,532800,532900,533100,533300,533400]
  @State Xizhang:Array<string>=["拉萨市", "日喀则市", "昌都市", "林芝市", "山南市", "那曲市", "阿里地区"]
  @State XizhangCode:Array<number>=[540100,540200,540300,540400,540500,540600,542500]
  @State Shanxi:Array<string>=["西安市", "铜川市", "宝鸡市", "咸阳市", "渭南市", "延安市", "汉中市","榆林市", "安康市", "商洛市"]
  @State ShanxiCode:Array<number>=[610100,610200,610300,610400,610500,610600,610700,610800,610900,611000]
  @State Gansu:Array<string>=["兰州市", "嘉峪关市", "金昌市", "白银市", "天水市", "武威市", "张掖市", "平凉市", "酒泉市", "庆阳市", "定西市", "陇南市", "临夏回族自治州", "甘南藏族自治州"]
  @State GansuCode:Array<number>=[620100,620200,620300,620400,620500,620600,620700,620800,620900,621000,621100,621200,622900,623000]
  @State Qinghai:Array<string>=["西宁市", "海东市", "海北藏族自治州", "黄南藏族自治州", "海南藏族自治州", "果洛藏族自治州", "玉树藏族自治州", "海西蒙古族藏族自治州"]
  @State QinghaiCode:Array<number>=[630100,630200,632200,632300,632500,632600,632700,632800]
  @State Ningxia:Array<string>=["银川市", "石嘴山市", "吴忠市", "固原市", "中卫市"]
  @State NingxiaCode:Array<number>=[640100,640200,640300,640400,640500]
  @State Xingjiang:Array<string>=["乌鲁木齐市", "克拉玛依市", "吐鲁番市", "哈密市", "昌吉回族自治州", "博尔塔拉蒙古自治州", "巴音郭楞蒙古自治州", "阿克苏地区", "克孜勒苏柯尔克孜自治州", "喀什地区", "和田地区", "伊犁哈萨克自治州", "塔城地区", "阿勒泰地区"]
  @State XingjiangCode:Array<number>=[650100,650200,650400,650500,652300,652700,652800,652900,653000,653100,653200,654000,654200,654300]
  @State Hongkong:Array<string>=["香港特别行政区"]
  @State HongkongCode:Array<number>=[810000]
  @State Aomeng:Array<string>=["澳门特别行政区"]
  @State AomnengCode:Array<number>=[820000]
  // @State AllCityCodeList: Array<number> = [441200,110000, 120000, 130000, 140000, 210000, 220000, 310000]
  @State AllCityCodeList1: Array<number> = [110000, 120000, 130100, 130200, 130300, 130400, 130500, 130600, 130700, 130800,
    130900, 131000, 131100, 140100, 140200, 140300, 140400, 140500, 140600, 140700, 140800, 140900, 141000, 141100, 150100, 150200, 150300, 150400, 150500, 150600, 150700, 150800, 150900,
    152200, 152500, 152900, 210100, 210200, 210300, 210400, 210500, 210600, 210700, 210800, 210900, 211000, 211100, 211200, 211300, 211400, 220100, 220200, 220300, 220400, 220500, 220600, 220700, 220800, 222400, 230100, 230200, 230300, 230400, 230500, 230600, 230700, 230800, 230900, 231000, 231100, 231200, 232700, 310000, 320100, 320200, 320300, 320400, 320500, 320600, 320700, 320800, 320900, 321000, 321100, 321200, 321300, 330100, 330200, 330300, 330400, 330500, 330600, 330700, 330800, 330900, 331000, 331100, 340100, 340200, 340300, 340400, 340500, 340600, 340700, 340800, 341000, 341100, 341200, 341300, 341500, 341600, 341700, 341800, 350100, 350200, 350300, 350400, 350500, 350600, 350700, 350800, 350900, 360100, 360200, 360300, 360400, 360500, 360600, 360700, 360800, 360900, 361000, 361100, 370100, 370200, 370300, 370400, 370500, 370600, 370700, 370800, 370900, 371000, 371100, 371300, 371400, 371500, 371600, 371700, 410100, 410200, 410300, 410400, 410500, 410600, 410700, 410800, 410900, 411000, 411100, 411200, 411300, 411400, 411500, 411600, 411700, 420100, 420200, 420300, 420500, 420600, 420700, 420800, 420900, 421000, 421100, 421200, 421300, 422800, 430100, 430200, 430300, 430400, 430500, 430600, 430700, 430800, 430900, 431000, 431100, 431200, 431300, 440100, 440200, 440300, 440400, 440500, 440600, 440700, 440800, 440900, 441200, 441300, 441400, 441500, 441600, 441700, 441800, 441900, 442000, 445100, 445200, 445300, 450100, 450200, 450300, 450400, 450500, 450600, 450700, 450800, 450900, 451000, 451100, 451200, 451300, 451400, 460100, 460200, 460300, 460400, 500000, 510100, 510300, 510400, 510500, 510600, 510700, 510800, 510900, 511000, 511100,
    511300, 511400, 511500, 511600, 511700, 511800, 511900, 512000, 513200, 513300, 513400, 520100, 520200, 520300, 520400, 520500, 520600, 522300, 522600, 522700, 530100, 530300, 530400, 530500, 530600, 530700, 530800, 530900, 532300, 532500, 532600, 532800, 532900, 533100, 533300, 533400, 540100, 540200, 540300, 540400, 540500, 540600, 542500, 610100, 610200, 610300, 610400, 610500, 610600, 610800, 610900, 611000, 620100, 620200, 620300, 620400, 620500, 620600, 620700, 620800, 620900, 621000, 621100, 621200, 622900, 623000, 630100, 630200, 632200, 632300, 632500, 632600, 632700, 632800, 640100, 640200, 640300, 640400, 640500, 650100, 650200, 650400, 650500, 652300, 652700, 652800, 652900, 653000, 653100, 653200, 654000, 654200, 654300, 810000, 820000
  ]
  @State AllCityNameList1: Array<string> =["北京市", "天津市", "石家庄市", "唐山市", "秦皇岛市", "邯郸市", "邢台市", "保定市", "张家口市", "承德市", "沧州市", "廊坊市", "衡水市", "太原市", "大同市", "阳泉市", "长治市", "晋城市", "朔州市", "晋中市", "运城市", "忻州市", "临汾市", "吕梁市", "呼和浩特市", "包头市", "乌海市", "赤峰市", "通辽市", "鄂尔多斯市", "呼伦贝尔市", "巴彦淖尔市", "乌兰察布市", "兴安盟", "锡林郭勒盟", "阿拉善盟", "沈阳市", "大连市", "鞍山市", "抚顺市", "本溪市", "丹东市", "锦州市", "营口市", "阜新市", "辽阳市", "盘锦市", "铁岭市", "朝阳市", "葫芦岛市", "长春市", "吉林市", "四平市", "辽源市", "通化市",
    "白山市", "松原市", "白城市", "延边朝鲜族自治州", "哈尔滨市", "齐齐哈尔市", "鸡西市", "鹤岗市", "双鸭山市", "大庆市", "伊春市", "佳木斯市", "七台河市", "牡丹江市", "黑河市", "绥化市", "大兴安岭地区", "上海市", "南京市", "无锡市", "徐州市", "常州市", "苏州市", "南通市", "连云港市", "淮安市", "盐城市", "扬州市", "镇江市", "泰州市", "宿迁市", "杭州市", "宁波市", "温州市", "嘉兴市", "湖州市", "绍兴市", "金华市", "衢州市", "舟山市", "台州市", "丽水市", "合肥市", "芜湖市", "蚌埠市", "淮南市", "马鞍山市", "淮北市", "铜陵市", "安庆市", "黄山市", "滁州市", "阜阳市", "宿州市", "六安市", "亳州市", "池州市", "宣城市", "福州市", "厦门市", "莆田市", "三明市", "泉州市", "漳州市", "南平市", "龙岩市", "宁德市", "南昌市", "景德镇市", "萍乡市", "九江市", "新余市", "鹰潭市", "赣州市", "吉安市", "宜春市", "抚州市", "上饶市", "济南市", "青岛市", "淄博市", "枣庄市", "东营市", "烟台市", "潍坊市", "济宁市", "泰安市", "威海市", "日照市", "临沂市", "德州市", "聊城市", "滨州市", "菏泽市", "郑州市", "开封市", "洛阳市", "平顶山市", "安阳市", "鹤壁市",
    "新乡市", "焦作市", "濮阳市", "许昌市", "漯河市", "三门峡市", "南阳市", "商丘市", "信阳市", "周口市", "驻马店市", "武汉市", "黄石市", "十堰市", "宜昌市", "襄阳市", "鄂州市", "荆门市", "孝感市", "荆州市", "黄冈市", "咸宁市", "随州市", "恩施土家族苗族自治州", "长沙市", "株洲市", "湘潭市", "衡阳市", "邵阳市", "岳阳市", "常德市", "张家界市", "益阳市", "郴州市", "永州市", "怀化市", "娄底市", "广州市", "韶关市", "深圳市", "珠海市", "汕头市", "佛山市", "江门市", "湛江市", "茂名市", "肇庆市", "惠州市", "梅州市", "汕尾市", "河源市", "阳江市", "清远市", "东莞市", "中山市", "潮州市", "揭阳市", "云浮市", "南宁市", "柳州市", "桂林市", "梧州市", "北海市", "防城港市", "钦州市", "贵港市", "玉林市", "百色市", "贺州市", "河池市", "来宾市", "崇左市", "海口市", "三亚市", "三沙市", "儋州市", "重庆市", "成都市", "自贡市", "攀枝花市", "泸州市", "德阳市", "绵阳市", "广元市", "遂宁市", "内江市", "乐山市", "南充市", "眉山市", "宜宾市", "广安市",
    "达州市", "雅安市", "巴中市", "资阳市", "阿坝藏族羌族自治州", "甘孜藏族自治州", "凉山彝族自治州", "贵阳市", "六盘水市", "遵义市", "安顺市", "毕节市", "铜仁市", "黔西南布依族苗族自治州", "黔东南苗族侗族自治州", "黔南布依族苗族自治州", "昆明市", "曲靖市", "玉溪市", "保山市", "昭通市", "丽江市", "普洱市", "临沧市", "楚雄彝族自治州", "红河哈尼族彝族自治州", "文山壮族苗族自治州", "西双版纳傣族自治州", "大理白族自治州", "德宏傣族景颇族自治州", "怒江傈僳族自治州", "迪庆藏族自治州", "拉萨市", "日喀则市", "昌都市", "林芝市", "山南市", "那曲市", "阿里地区", "西安市", "铜川市", "宝鸡市", "咸阳市", "渭南市", "延安市", "榆林市", "安康市", "商洛市", "兰州市", "嘉峪关市", "金昌市", "白银市", "天水市", "武威市", "张掖市", "平凉市", "酒泉市", "庆阳市", "定西市", "陇南市", "临夏回族自治州", "甘南藏族自治州", "西宁市", "海东市", "海北藏族自治州", "黄南藏族自治州", "海南藏族自治州", "果洛藏族自治州", "玉树藏族自治州", "海西蒙古族藏族自治州", "银川市", "石嘴山市", "吴忠市", "固原市", "中卫市", "乌鲁木齐市", "克拉玛依市", "吐鲁番市", "哈密市",
    " 昌吉回族自治州", " 博尔塔拉蒙古自治州", " 巴音郭楞蒙古自治州", " 阿克苏地区", " 克孜勒苏柯尔克孜自治州", " 喀什地区", " 和田地区", " 伊犁哈萨克自治州", " 塔城地区", " 阿勒泰地区",  "香港特别行政区", "澳门特别行政区"
  ]
  ci:Array<string>=[]
  // @State AllCityNameList: Array<string> = ["肇庆市","北京市", "天津市", "河北省", "山西省", "辽宁省", "吉林省", "上海市"]
  // 接受数据的载体
  @State cityCodeList: number[] = []
  @State cityNameList: string[] = []
  @State cityName:string=""
  onPageShow(){
    let params = router.getParams() as Record<string,Object>
    if(params){
      this.cityCodeList = params["codes"] as number[]
      this.cityNameList = params["names"] as string[]
      this.cityName = params["cityN"] as string
      this.Province()
    }
  }
  aboutToAppear(){
    this.Province()
  }
  async Province() {
    switch (this.cityName) {
      case "北京市":
        this.AllCityNameList1 = this.Beijing
        this.AllCityCodeList1 = this.BeijingCode
        break
      case "天津市":
        this.AllCityNameList1 = this.Tianjing
        this.AllCityCodeList1 = this.TianjingCode
        break
      case "河北省":
        this.AllCityNameList1 = this.Hebei
        this.AllCityCodeList1 = this.HebeiCode
        break
      case "山西省":
        this.AllCityNameList1 = this.Sanxi
        this.AllCityCodeList1 = this.SanxiCode
        break
      case "内蒙古自治区":
        this.AllCityNameList1 = this.Neimengu
        this.AllCityCodeList1 = this.NeimenguCode
        break
      case "辽宁省":
        this.AllCityNameList1 = this.Liaonin
        this.AllCityCodeList1 = this.LiaoninCode
        break
      case "吉林省":
        this.AllCityNameList1 = this.Jilin
        this.AllCityCodeList1 = this.JilinCode
        break
      case "黑龙江省":
        this.AllCityNameList1 = this.Heilongjiang
        this.AllCityCodeList1 = this.HeilongjiangCode
        break
      case "上海市":
        this.AllCityNameList1 = this.Shanghai
        this.AllCityCodeList1 = this.ShanghaiCode
        break
      case "江苏省":
        this.AllCityNameList1 = this.Jiangsu
        this.AllCityCodeList1 = this.JiangsuCode
        break
      case "浙江省":
        this.AllCityNameList1 = this.Zhejiang
        this.AllCityCodeList1 = this.ZhejiangCode
        break
      case "安徽省":
        this.AllCityNameList1 = this.Anhui
        this.AllCityCodeList1 = this.AnhuiCode
        break
      case "福建省":
        this.AllCityNameList1 = this.Fujian
        this.AllCityCodeList1 = this.FujianCode
        break
      case "江西省":
        this.AllCityNameList1 = this.Jiangxi
        this.AllCityCodeList1 = this.JiangxiCode
        break
      case "山东省":
        this.AllCityNameList1 = this.Shangdong
        this.AllCityCodeList1 = this.ShangdongCode
        break
      case "河南省":
        this.AllCityNameList1 = this.Henan
        this.AllCityCodeList1 = this.HenanCode
        break
      case "湖北省":
        this.AllCityNameList1 = this.Hubei
        this.AllCityCodeList1 = this.HubeiCode
        break
      case "湖南省":
        this.AllCityNameList1 = this.Hunan
        this.AllCityCodeList1 = this.HunanCode
        break
      case "广东省":
        this.AllCityNameList1 = this.Guangdong
        this.AllCityCodeList1 = this.GuangdongCode
        break
      case "广西壮族自治区":
        this.AllCityNameList1 = this.Guangxi
        this.AllCityCodeList1 = this.GuangxiCode
        break
      case "海南省":
        this.AllCityNameList1 = this.Hainan
        this.AllCityCodeList1 = this.HainanCode
        break
      case "重庆市":
        this.AllCityNameList1 = this.Chongqi
        this.AllCityCodeList1 = this.ChongqiCode
        break
      case "四川省":
        this.AllCityNameList1 = this.Sichuan
        this.AllCityCodeList1 = this.SichuanCode
        break
      case "贵州省":
        this.AllCityNameList1 = this.Guizhou
        this.AllCityCodeList1 = this.GuizhouCode
        break
      case "云南省":
        this.AllCityNameList1 = this.Yunnan
        this.AllCityCodeList1 = this.YunnanCode
        break
      case "西藏自治区":
        this.AllCityNameList1 = this.Xizhang
        this.AllCityCodeList1 = this.XizhangCode
        break
      case "陕西省":
        this.AllCityNameList1 = this.Shanxi
        this.AllCityCodeList1 = this.ShanxiCode
        break
      case "甘肃省":
        this.AllCityNameList1 = this.Gansu
        this.AllCityCodeList1 = this.GansuCode
        break
      case "青海省":
        this.AllCityNameList1 = this.Qinghai
        this.AllCityCodeList1 = this.QinghaiCode
        break
      case "宁夏回族自治区":
        this.AllCityNameList1 = this.Ningxia
        this.AllCityCodeList1 = this.NingxiaCode
        break
      case "新疆维吾尔自治区":
        this.AllCityNameList1 = this.Xingjiang
        this.AllCityCodeList1 = this.XingjiangCode
        break
      case "香港特别行政区":
        this.AllCityNameList1 = this.Hongkong
        this.AllCityCodeList1 = this.HongkongCode
        break
      case "澳门特别行政区":
        this.AllCityNameList1 = this.Aomeng
        this.AllCityCodeList1 = this.AomnengCode
        break
    }
  }
  build() {
    Column() {
      Row() {
        Text("添加城市列表").fontSize(35).fontColor(Color.White)
        Blank()
        Button("完成").fontSize(26).backgroundColor("")
          .onClick(()=>{
            AppStorage.setOrCreate('updatedCodes', this.cityCodeList)
            AppStorage.setOrCreate('updatedNames', this.cityNameList)
            router.back()
          })
      }.height("10%").width("95%")

      Column() {
        List() {
          ForEach(this.AllCityNameList1, (name: string) => {
            ListItem() {
              if (this.cityNameList.includes(name)) {
                Column() {
                  Row() {
                    Text(name).fontSize(35).fontColor(Color.White).width("60%").margin({ top: 20, left: 30 })
                    Blank()
                    Text("已添加").backgroundColor("").fontSize(18)
                      .margin({ top: 5 }).opacity(0.8)
                  }.width("100%")

                  Blank()
                  Divider().strokeWidth(5)
                }.height(90).width("100%").margin({ top: 20 })
                .backgroundColor("#4682b4")
              } else {
                Column() {
                  Row() {
                    Text(name).fontSize(35).fontColor(Color.White).width("60%").margin({ top: 20, left: 30 })
                    Blank()
                    Button("添加").backgroundColor("").fontSize(18)
                      .margin({right:5})
                      .onClick(()=>{
                        //   根据name 来获取所在索引
                        let index = this.AllCityNameList1.findIndex(obj=>obj===name)
                        //   根据获得的索引,来获取城市的对应代码
                        let cityCode:number = this.AllCityCodeList1[index]
                        //   将编码加入列表
                        this.cityCodeList.push(cityCode)
                        this.cityNameList.push(name)
                      })
                  }.width("100%")

                  Blank()
                  Divider().strokeWidth(5)
                }.height(90).width("100%").margin({ top: 20 })
              }
            }
          })
        }
      }.width("100%").height("90%")
    }.width("100%").height("100%").backgroundColor("#87CEEB")
  }
}