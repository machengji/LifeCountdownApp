import Foundation

/// 哲学箴言与生命随想数据结构
struct PhilosophyQuote: Identifiable, Codable {
    let id: UUID
    let content: String
    let shortContent: String
    let author: String
    let source: String
    
    init(id: UUID = UUID(), content: String, shortContent: String, author: String, source: String = "") {
        self.id = id
        self.content = content
        self.shortContent = shortContent
        self.author = author
        self.source = source
    }
}

/// 哲学经典格言库
enum PhilosophyQuoteRepository {
    static let quotes: [PhilosophyQuote] = [
        PhilosophyQuote(
            content: "向死而生。只有当我们真正认识到生命的有限，才能唤醒对生命无限的热爱与珍重。",
            shortContent: "向死而生，在有限岁月里唤醒无限热爱。",
            author: "海德格尔",
            source: "《存在与时间》"
        ),
        PhilosophyQuote(
            content: "你所度过的每一个今日，都是余生中最年轻的一天。",
            shortContent: "每一个今日，都是你余生中最年轻的一天。",
            author: "梭罗",
            source: "《瓦尔登湖》"
        ),
        PhilosophyQuote(
            content: "不要为不可挽回的昨天叹息，也不要为尚未到来的明天焦虑，专注地活在此刻。",
            shortContent: "不叹息昨天，不焦虑明天，专注活在此刻。",
            author: "奥勒留",
            source: "《沉思录》"
        ),
        PhilosophyQuote(
            content: "生命并不是以你活了多久来衡量，而是以那些令你屏息凝神的瞬间来丈量。",
            shortContent: "生命由那些令你屏息凝神的瞬间来丈量。",
            author: "塞涅卡",
            source: "《论生命之短暂》"
        ),
        PhilosophyQuote(
            content: "世界上只有一种真正的英雄主义，那就是认清生活的真相后依然热爱生活。",
            shortContent: "认清生活的真相之后，依然满怀热忱。",
            author: "罗曼·罗兰",
            source: "《米开朗琪罗传》"
        ),
        PhilosophyQuote(
            content: "未曾哭过长夜的人，不足以语人生；未曾凝视终点的人，不足以明当下。",
            shortContent: "凝视过远方终点的人，更懂得珍惜当下。",
            author: "歌德",
            source: "《浮士德》"
        ),
        PhilosophyQuote(
            content: "时间的沙漏永远在流淌，唯有用热爱雕刻的时光，才能对抗虚无。",
            shortContent: "唯有用热爱雕刻的时光，方能对抗虚无。",
            author: "加缪",
            source: "《局外人》"
        ),
        PhilosophyQuote(
            content: "我们无法延长生命的绝对长度，但可以无限拓展生命的密度与宽度。",
            shortContent: "纵无法延长生命长度，亦可拓宽生命密度。",
            author: "蒙田",
            source: "《随笔集》"
        ),
        // MARK: - 中国古典哲思与诗词
        PhilosophyQuote(
            content: "子在川上曰：逝者如斯夫，不舍昼夜。",
            shortContent: "逝者如斯夫，不舍昼夜。",
            author: "孔子",
            source: "《论语·子罕》"
        ),
        PhilosophyQuote(
            content: "人生天地之间，若白驹之过隙，忽然而已。",
            shortContent: "人生若白驹过隙，忽然而已。",
            author: "庄子",
            source: "《庄子·知北游》"
        ),
        PhilosophyQuote(
            content: "且夫水之积也不厚，则其负大舟也无力。风之积也不厚，则其负大翼也无力。",
            shortContent: "厚积而薄发，方能负大舟与大翼。",
            author: "庄子",
            source: "《庄子·逍遥游》"
        ),
        PhilosophyQuote(
            content: "盛年不重来，一日难再晨。及时当勉励，岁月不待人。",
            shortContent: "盛年不重来，及时当勉励。",
            author: "陶渊明",
            source: "《杂诗·其一》"
        ),
        PhilosophyQuote(
            content: "夫天地者万物之逆旅也，光阴者百代之过客也。而浮生若梦，为欢几何？",
            shortContent: "光阴者百代之过客，浮生为欢几何。",
            author: "李白",
            source: "《春夜宴从弟桃花园序》"
        ),
        PhilosophyQuote(
            content: "竹杖芒鞋轻胜马，谁怕？一蓑烟雨任平生。",
            shortContent: "竹杖芒鞋轻胜马，一蓑烟雨任平生。",
            author: "苏轼",
            source: "《定风波》"
        ),
        PhilosophyQuote(
            content: "寄蜉蝣于天地，渺沧海之一粟。哀吾生之须臾，羡长江之无穷。",
            shortContent: "寄蜉蝣于天地，珍惜须臾寸光。",
            author: "苏轼",
            source: "《前赤壁赋》"
        ),
        PhilosophyQuote(
            content: "人生到处知何似，应似飞鸿踏雪泥。泥上偶然留指爪，鸿飞那复计东西。",
            shortContent: "人生如飞鸿踏雪泥，偶然留指爪。",
            author: "苏轼",
            source: "《和子由渑池怀旧》"
        ),
        PhilosophyQuote(
            content: "行到水穷处，坐看云起时。偶然值林叟，谈笑无还期。",
            shortContent: "行到水穷处，坐看云起时。",
            author: "王维",
            source: "《终南别业》"
        ),
        PhilosophyQuote(
            content: "莫道桑榆晚，为霞尚满天。",
            shortContent: "莫道桑榆晚，为霞尚满天。",
            author: "刘禹锡",
            source: "《酬乐天咏老见示》"
        ),
        PhilosophyQuote(
            content: "夫人之相与，俯仰一世。虽趣舍万殊，静躁不同，当其欣于所遇，暂得于己，快然自足。",
            shortContent: "俯仰一世，欣于所遇，快然自足。",
            author: "王羲之",
            source: "《兰亭集序》"
        ),
        PhilosophyQuote(
            content: "日月忽其不淹兮，春与秋其代序。路漫漫其修远兮，吾将上下而求索。",
            shortContent: "路漫漫其修远兮，吾将上下而求索。",
            author: "屈原",
            source: "《离骚》"
        ),
        PhilosophyQuote(
            content: "合抱之木，生于毫末；九层之台，起于累土；千里之行，始于足下。",
            shortContent: "千里之行，始于足下。",
            author: "老子",
            source: "《道德经》"
        ),
        PhilosophyQuote(
            content: "你未看此花时，此花与汝心同归于寂；你来看此花时，则此花颜色一时明白起来。",
            shortContent: "用心凝望之时，万千花色自会明了。",
            author: "王阳明",
            source: "《传习录》"
        ),
        PhilosophyQuote(
            content: "劝君莫惜金缕衣，劝君惜取少年时。花开堪折直须折，莫待无花空折枝。",
            shortContent: "莫惜金缕衣，惜取少年时。",
            author: "杜秋娘",
            source: "《金缕衣》"
        ),
        // MARK: - 中国现当代文学与散文
        PhilosophyQuote(
            content: "燕子去了，有再来的时候；杨柳枯了，有再青的时候；桃花谢了，有再开的时候。但是，聪明的，你告诉我，我们的日子为什么一去不复返呢？",
            shortContent: "时光一去不复返，唯当珍惜当下。",
            author: "朱自清",
            source: "《匆匆》"
        ),
        PhilosophyQuote(
            content: "死是一件不必急于求成的事，死是一个必然会降临的节日。",
            shortContent: "把活着的每一天，都当作珍贵馈赠。",
            author: "史铁生",
            source: "《我与地坛》"
        ),
        PhilosophyQuote(
            content: "生病的经验是一步步懂得满足。发烧了，才知道不发烧的日子多么清爽。",
            shortContent: "寻常安康的每一日，皆值得满足。",
            author: "史铁生",
            source: "《病隙碎笔》"
        ),
        PhilosophyQuote(
            content: "使人生圆滑进行的微妙的要素，莫如“渐”；造物主骗人的手段，也莫如“渐”。",
            shortContent: "时光流逝于无形，唯有觉察方懂珍惜。",
            author: "丰子恺",
            source: "《渐》"
        ),
        PhilosophyQuote(
            content: "一定要爱着点什么，恰似草木对光阴的钟情。",
            shortContent: "一定要爱着点什么，如草木恋光阴。",
            author: "汪曾祺",
            source: "《人间草木》"
        ),
        PhilosophyQuote(
            content: "我行过许多地方的桥，看过许多次数的云，喝过许多种类的酒，却只爱过一个正当最好年龄的人。",
            shortContent: "行过万千风景，只珍惜眼前相伴人。",
            author: "沈从文",
            source: "《湘行书简》"
        ),
        PhilosophyQuote(
            content: "成功的花，人们只惊慕她现时的明艳！然而当初她的芽儿，浸透了奋斗的泪泉，洒遍了牺牲的血雨。",
            shortContent: "每一朵明艳的花，都曾被时光浇灌。",
            author: "冰心",
            source: "《繁星》"
        ),
        PhilosophyQuote(
            content: "其实地上本没有路，走的人多了，也便成了路。",
            shortContent: "地上本无路，走的人多了便成了路。",
            author: "鲁迅",
            source: "《故乡》"
        ),
        PhilosophyQuote(
            content: "时间就像海绵里的水，只要愿挤，总还是有的。",
            shortContent: "时间如海绵里的水，愿挤总会有。",
            author: "鲁迅",
            source: "《华盖集》"
        ),
        PhilosophyQuote(
            content: "要享受悠闲的生活，只要一种艺术家的性情，在一种全然悠闲的情绪中，去消遣一个闲暇无事的下午。",
            shortContent: "以从容之心，安享每一个闲暇午后。",
            author: "林语堂",
            source: "《生活的艺术》"
        ),
        PhilosophyQuote(
            content: "最令人怵目惊心的一件事，是看着钟表上的秒针一下一下地移动，每移动一下就是表示我们的寿命已经缩短了一部分。",
            shortContent: "秒针每走一格，都在提醒珍惜此刻。",
            author: "梁实秋",
            source: "《时间即生命》"
        ),
        PhilosophyQuote(
            content: "从前的日色变得慢，车，马，邮件都慢，一生只够爱一个人。",
            shortContent: "从前日色慢，一生只够爱一个人。",
            author: "木心",
            source: "《从前慢》"
        ),
        PhilosophyQuote(
            content: "阿尔卑斯山谷中有一条大汽车路，两旁景物极美，路上插着一个标语牌劝告游人说：慢慢走，欣赏啊！",
            shortContent: "慢慢走，欣赏沿途的风景啊！",
            author: "朱光潜",
            source: "《谈美》"
        ),
        // MARK: - 西方哲学与思想经典
        PhilosophyQuote(
            content: "每一个不曾起舞的日子，都是对生命的辜负。",
            shortContent: "每个不曾起舞的日子，都是对生命的辜负。",
            author: "尼采",
            source: "《查拉图斯特拉如是说》"
        ),
        PhilosophyQuote(
            content: "凡杀不死我的，必使我更强大。",
            shortContent: "凡杀不死我的，必使我更强大。",
            author: "尼采",
            source: "《偶像的黄昏》"
        ),
        PhilosophyQuote(
            content: "普通人只想到如何度过时间，有才能的人设法利用时间。",
            shortContent: "别只想着打发时间，要去丰盈时间。",
            author: "叔本华",
            source: "《人生的智慧》"
        ),
        PhilosophyQuote(
            content: "人只不过是一根苇草，是自然界最脆弱的东西；但他是一根能思想的苇草。",
            shortContent: "人虽如苇草脆弱，却因思想而高贵。",
            author: "帕斯卡尔",
            source: "《思想录》"
        ),
        PhilosophyQuote(
            content: "有两种东西，我对它们的思考越是深沉和持久，它们在我心灵中唤起的惊奇和敬畏就会日新月异：头顶的星空和心中的道德律。",
            shortContent: "常怀敬畏：头顶星空与心中律法。",
            author: "康德",
            source: "《实践理性批判》"
        ),
        PhilosophyQuote(
            content: "困扰人们的并非事物本身，而是人们对事物的看法。",
            shortContent: "困扰你的非事物本身，而是心之所见。",
            author: "爱比克泰德",
            source: "《手册》"
        ),
        PhilosophyQuote(
            content: "你热爱生命吗？那么别浪费时间，因为时间是组成生命的材料。",
            shortContent: "热爱生命，便莫虚度组成生命的时光。",
            author: "富兰克林",
            source: "《穷理查年鉴》"
        ),
        PhilosophyQuote(
            content: "我们并不是拥有太少的时间，而是浪费了太多的时间。",
            shortContent: "并非时间太少，而是虚度了太多。",
            author: "塞涅卡",
            source: "《论生命之短暂》"
        ),
        PhilosophyQuote(
            content: "你生命的幸福取决于你思想的品质。",
            shortContent: "生命的幸福，取决于思想的品质。",
            author: "奥勒留",
            source: "《沉思录》"
        ),
        PhilosophyQuote(
            content: "把每一天都刻在心里：这是一年之中最美好的一天。",
            shortContent: "铭记于心：今日乃一年中最美的一天。",
            author: "爱默生",
            source: "《社会与孤独》"
        ),
        PhilosophyQuote(
            content: "自由人最少想到死，他的智慧不是关于死的默念，而是关于生的沉思。",
            shortContent: "智慧不是默念死亡，而是沉思生命。",
            author: "斯宾诺莎",
            source: "《伦理学》"
        ),
        PhilosophyQuote(
            content: "未经省察的人生是不值得过的。",
            shortContent: "未经省察的人生，不值得度过。",
            author: "苏格拉底",
            source: "《申辩篇》"
        ),
        // MARK: - 世界文学与诗意名篇
        PhilosophyQuote(
            content: "正是你为你的玫瑰花费的时间，才使你的玫瑰变得如此重要。",
            shortContent: "你花费的心血与时光，让所爱独一无二。",
            author: "圣埃克苏佩里",
            source: "《小王子》"
        ),
        PhilosophyQuote(
            content: "生如夏花之绚烂，死如秋叶之静美。",
            shortContent: "生如夏花之绚烂，死如秋叶之静美。",
            author: "泰戈尔",
            source: "《飞鸟集》"
        ),
        PhilosophyQuote(
            content: "天空没有留下翅膀的痕迹，但我已经飞过。",
            shortContent: "天空未留痕迹，但我已经飞过。",
            author: "泰戈尔",
            source: "《飞鸟集》"
        ),
        PhilosophyQuote(
            content: "你们想衡量那无量无垠的时间，然而你们内在的永恒，知道生命是无涯的。",
            shortContent: "内在的永恒深知，此刻即是无限。",
            author: "纪伯伦",
            source: "《先知》"
        ),
        PhilosophyQuote(
            content: "对河流来说，只有当下，既没有过去的影子，也没有未来的影子。",
            shortContent: "如大河奔流，万物只存在于当下。",
            author: "赫尔曼·黑塞",
            source: "《悉达多》"
        ),
        PhilosophyQuote(
            content: "要耐心对待心中所有尚未解决的疑问，现在就去生活，或许不知不觉间，你便活进了答案之中。",
            shortContent: "先认真生活，终将不知不觉活进答案。",
            author: "里尔克",
            source: "《给青年诗人的信》"
        ),
        PhilosophyQuote(
            content: "真正的发现之旅不在于寻找新的风景，而在于拥有新的眼光。",
            shortContent: "真正的发现，在于以新的眼光看世界。",
            author: "普鲁斯特",
            source: "《追忆似水年华》"
        ),
        PhilosophyQuote(
            content: "一个人生命中最大的幸运，莫过于在他的人生中途，即在他年富力强时发现了自己生活的使命。",
            shortContent: "人生至幸，乃在盛年觅得生命使命。",
            author: "斯蒂芬·茨威格",
            source: "《人类群星闪耀时》"
        ),
        PhilosophyQuote(
            content: "一个人并不是生来要给打败的，你尽可以把他消灭掉，可就是打不败他。",
            shortContent: "可以被消灭，但绝不轻言被打败。",
            author: "海明威",
            source: "《老人与海》"
        ),
        PhilosophyQuote(
            content: "满地都是六便士，他却抬头看见了月亮。",
            shortContent: "满地都是六便士，别忘了抬头看月亮。",
            author: "毛姆",
            source: "《月亮与六便士》"
        ),
        PhilosophyQuote(
            content: "在刺激与回应之间留有一段空间，在这段空间里，我们拥有选择回应方式的自由与力量。",
            shortContent: "在刺激与回应之间，藏着选择的自由。",
            author: "维克多·弗兰克尔",
            source: "《活出生命的意义》"
        ),
        PhilosophyQuote(
            content: "世界上最强大的两位战士，是耐心与时间。",
            shortContent: "世间最强大的战士，是耐心与时间。",
            author: "托尔斯泰",
            source: "《战争与和平》"
        )
    ]
    
    /// 根据当前日期稳定获取今日格言（每日固定，次日自动切换）
    static func todayQuote(for date: Date = Date()) -> PhilosophyQuote {
        let calendar = Calendar.current
        let dayOfYear = calendar.ordinality(of: .day, in: .year, for: date) ?? 0
        let index = dayOfYear % quotes.count
        return quotes[index]
    }
}
