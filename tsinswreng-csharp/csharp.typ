#import "@local/tsinswreng-scriptorium:0.1.0": *
#show: _Show

#H[C\#項目規範][
	#H[類型別名][
		僅用于有csproj的項目,
		不用于腳本項目如csx(dotnet script)
		```cs
		global using i32 = int;//i: 整數; u: 無符號整數; f: 浮點數; 其他依此類推
		global using str = string;
		global using obj = object;
		global using nil = object; // 專門用來表示null
		global using CT = CancellationToken;
		```

		全局變量:`const nil NIL = null`
	]


	#H[異步函數規範][
		- 約定 最後一個參數聲明爲`CT Ct`的爲異步函數、不需要加`Async`後綴
		- 異步函數不返回值時、返回值聲明爲`Task<nil>`、不用無泛型的Task
		- 異步函數實現(有方法體的即函數實現)一定要加`async`
		正確示例:
		```cs
		async Task<nil> WriteToFile(str FilePath, str Content, CT Ct){
			...
			return NIL;
		}
		```
	]

	#H[AOT][
		除非特殊說明、
		*!!!所有代碼必須兼容AOT!!!*
		- 禁止使用一切不兼容AOT的反射, Emit等
		- 禁止在表達式樹外使用匿名對象
		- 禁止使用dynamic
	]

	#H[代碼風格][
		- 左大括號不換行
		- #[
				除`getter/setter`和lambda外、在類型中定義與實現的普通方法 禁止使用`=>`寫法。
				即使只有一行代碼也要寫成傳統的大括弧+return的函數體形式。
			]
		- #[if語句和循環 必須打大括號]

		#H[使用更先進 更簡便的語法][
			#H[字符串避免轉義][
				多用C\#文本塊語法,
				不允許手動轉義。
				錯誤示例:
				```cs
				var LoginJson = $"{{\"username\":\"admin\",\"password\":\"{Password}\"}}"; 
				```

				正確示例
				````cs
				var LoginJson = $$"""{"username":"admin","password":"{{Password}}"}""";
				````
			]
			#H[用更簡單的列表字面量語法][
				錯誤示例:
				```cs
				await Exe("git", new List<str>{"commit", "-m", "init"}, Ct);
				```
				`new str[]{}`等同樣不要用

				正確示例:
				````cs
				await Exe("git", ["commit", "-m", "init"], Ct);
				````
			]
			#H[調用構造函數時能略類名的就省略][
				能寫`new()`的就不要寫`new 類型名()`,
				尤其是函數傳參時。
				錯誤示例:

				正確示例:
				````cs
				await Cp(src, dst, new OptCp(Overwrite: true), Ct);
				````

				正確示例:
				````cs
				await Cp(src, dst, new(Overwrite: true), Ct);
				````
			]
		]

		#H[類型名命名規範][
			前綴命名:
			- IXxx: interface
			- EXxx: enum
			- PoXxx: 實體類, 對應數據庫中的表
			- SvcXxx: Xxx服務類
			- DaoXxx: 數據訪問層
			- CtrlrXxx: WebApi端點(Controller)
			- DtoXxx: 數據傳輸對像
			- ReqXxx: 請求/入參Dto
			- ResXxx: 響應/返回值Dto
			- KeysXxx: 鍵名枚舉(注意禁止到處硬編碼字符串鍵名, 須在統一的類中定義好再引用)
			- ViewXxx: 視圖
			- VmXxx: 視圖模型
			- ToolXxx: 工具
			- OptXxx: Options
			- MkrXxx: Xxx Maker (工廠 等)
			- #[I_Xxx: 只有一個Xxx成員的接口,
					例:
					```cs
					public partial interface I_Id<T>
					{
						public T Id { get; set; }
					}
					```
				]
			前綴可組合 如 ISvcXxx: Xxx服務接口

			後綴命名:
			- XxxExtn: 放擴展方法的類。 `extension(Xxx z){}`
			- IXxxExtn: `extension(IXxx z){}`
		]

		#H[變量名命名規範][
			- #[除函數中的局部變量外、所有標識符(包括函數參數)都用大駝峯! 首字母要大寫!
					```cs
					public class SvcUser{
						public Task<ResLogout> Logout(IFnCtx? Ctx, Ct CT){
							var curTime = new UnixMs(); //僅函數中局部變量用小駝峯
							return ...;
						}

					}
					```
				]
			- private, protected, internal 變量, 應寫成 `MyPrivateVar`, 不用`_myPrivateVar`。
			- #[`public SomType _MyVar` 表示該字段爲寬鬆約定的 語義上的 非強制的 私有字段。
					個人傾向 靈活性優先, 傾向多使用public修飾。
					當一個字段 語義上爲私有但實際爲public時, 用下劃線+大駝峯如`_MyVar`
				]
		]

	]

	#H[Json序列化][
		方便依賴注入時就注入`IJsonSerializer`,
		來自`Tsinswreng.CsJson`庫。
		不方便依賴注入 想直接用時 就用`AppJson.Inst`。
		這兩樣都由項目基礎設施提供,
		若缺則應請示用戶。
	]

	#H[鍵枚舉][
		如配置文件的鍵等。
		用`Tsinswreng.CsKeyNode`庫的範式。
		絕對禁止硬編碼。
	]
]//~C\#項目規範


#H[其他相關skill][
	#I[csharp-dev-kit][
		包含以下內容:
		#I[csctx][
			`CsCtx`庫`IFnCtx`函數上下文使用說明
		]
		#I[csjson][
			`CsJson`庫使用規範。
			提供了統一的、基於標準型封裝的Json序列化接口
			與實現。
			Json操作應使用此庫。
		]
		#I[cskeynode][
			`CsKeyNode`庫使用規範。
			定義 異常鍵/I18n鍵/配置鍵 應使用此庫。
		]
		#I[cserr][
			`CsErr`庫使用規範。
			業務層異常處理應使用此庫
		]
		#I[csi18n][
			`CsI18n`庫使用規範。
			多語言本地化應使用此庫
		]
		#I[csentity][
			`CsEntity`庫使用規範。
			此庫提供了實體類、強類型ULID的框架。
		]
		#I[csrefl][
			`CsRefl`庫使用規範。
			提供了統一的反射接口
			以及兩套兼容AOT的實現。
		]
	]
	#I[cstreetest][
		`CsTreeTest`測試庫的用法。
		寫測試應使用此庫
	]
	#I[csharp-doc-attr][
		`[Doc()]`註釋寫法規範
	]

	#I[cssql][
		`CsSql`庫使用規範。
		ORM應使用此庫。
	]

	#I[avalonia][
		Avalonia項目開發規範
	]
]

#H[TswgCsTpl_App式的程序集劃分規範][
	TswgCsTpl_App 是 C\#全棧應用 的 項目模板,
	用于新建項目,
	也則爲既有項目的重構/改造的範本。


	假設我們要做一個背單詞應用,
	這整個應用支持以下功能:
	#I[用戶詞庫CRUD]
	#I[用戶登錄]
	#I[用戶詞庫雲端同步]
	#I[服務端後臺管理]

	我們需要客戶端支持以下形態:
	#I[客戶端的形態][
		#Ol[
			#I[本地客戶端-服務端][
				特點:
				客戶端程序運行在操作系統上,
				能讀寫本地文件。
				#Ul[
					#I[一部分涉及數據讀寫的業務邏輯只需本地操作, 執行在客戶機上][
						如 用戶詞庫CRUD
					]
					#I[一部分業務邏輯執行在遠程的服務端上,
						由客戶端向服務端發網絡請求而發起][
						如登錄, 用戶詞庫雲端同步
					]
				]
			]
			#I[瀏覽器-服務端][
				瀏覽器充當客戶端,
				除localStorage這類臨時儲存之外,
				不能讀寫本地文件,
				所有涉及數據讀寫的業務邏輯都在服務端上執行
			]
		]
	]

	程序集劃分要點:
	#I[核心目標: 避免重復代碼]
	手段:
	#I[接口隔離]
	#I[依賴倒置]

	以 用戶詞庫CRUD 操作爲例,
	不管甚麼形態,
	該操作的數據庫讀寫邏輯都是一樣的。
	當 運行形態是 本地客戶端-服務端 時:
	該操作 執行在本地客戶端;
	當 運行形態是 瀏覽器-服務器時:
	該操作 執行在服務端;

	故同樣的代碼只應該寫一份,
	不應該 寫多份同樣的邏輯

	#H[平臺無關][
		根據以上需求,
		引出 兩種平臺無關 的概念:
		#Ol[
			#I[不含Web的平臺無關][
				完全平臺無關的意思是:
				能編譯並運行在不同的平臺上(不包括Web)。

				這就要求:
				#Ul[
					#I[不能調用平臺專有API][
						如 禁止 PInvoke user32.dll;
						禁止調用shell命令
					]
				]
			]
			
			#I[完全平臺無關][
				完全平臺即在 不含Web的平臺無關 的基礎上,
				要能兼容Web平臺。
				這就有額外的要求:
				#Ul[
					#I[不能做文件IO][
						因爲Web平臺不能做文件IO,
						故要求一切平臺無關的程序集都禁止做文件IO。
						也不能操作數據庫
					]
				]
			]
			
			不管你是哪種平臺無關,
			根據規範,
			所有文件讀寫操作都應依賴接口。
			具體看 csharp skill提到的`System.IO.Abstractions`

			不同程序集的平臺無關性的要求:
			#Ul[
				#I[入口程序集默認不要求平臺無關]
				#I[Biz系程序集 只要求 不含Web的平臺無關][
					因爲Biz系程序集會讀寫文件/操作數據庫。
					雖然像NAME.Biz程序集做 讀寫文件/操作數據庫的時候
					是通過接口來操作的,
					不是直接做,
					但Browser上也沒有這些東西。
					故然。
				]
				#I[其餘程序集默認完全平臺無關][]
			]
		]
	]



	根據如上需求,
	作出如下程序集劃分規範。

	#H[程序集劃分][
		後文中用`NAME`代替實際項目名
		#H[NAME.Core][
			完全平臺無關。
			所有程序集都引用此程序集,
			是整個程序集依賴圖 的 起始節點。
			用來放所有程序集都會用到之物
			如
			- 基礎設施,
			- 共用的模型類
			- 共用接口
			- 完全平臺無關的共用的邏輯/工具
			 等等。
		]

		#H[NAME.Client][
			完全平臺無關。
			引用以下程序集:
			#I[NAME.Core]
			職責:
			類似于Core的定位和職責,
			但他只放客戶端要用到的,
			Server用不到的部分。
		]

		#H[NAME.Client.Net][
			完全平臺無關。
			引用以下程序集:
			#I[NAME.Core]
			#I[NAME.Client]
			實現Core與Client中的部分接口
			職責:
			封裝所有客戶端(本地,瀏覽器)都會發的網絡請求。
			如背單詞APP例中的 登錄 即屬這一類
		]

		#H[NAME.Biz][
			不含Web的平臺無關。
			引用以下程序集:
			#I[NAME.Core]
			服務端與客戶端共用的業務實現部分
			如 Dao 與 Svc。
			實現Core中的部分接口,
			只依賴 NAME.Core 的契約 與 ORM的接口,
			不依賴具體數據庫類型,
			故本地客戶端與服務端能跑同一份代碼
		]
		#H[NAME.Biz.LocalClient][
			不含Web的平臺無關。
			引用以下程序集:
			#I[NAME.Core]
			#I[NAME.Biz]
			#I[NAME.Client]
			實現Core與Client中的部分接口
			職責:
			本地客戶端 數據讀寫 業務實現。

		]
		#H[NAME.Biz.Server][
			不含Web的平臺無關。
			引用以下程序集:
			#I[NAME.Core]
			#I[NAME.Biz]
			遠程服務端。
			實現Core中的少量部分接口
		]

		#H[NAME.Biz.RemoteClient][
			完全平臺無關。
			引用以下程序集:
			#I[NAME.Core]
			#I[NAME.Client]

			RemoteClient是給瀏覽器客戶端(NAME.Browser)用的業務邏輯實現,
			地位上相當於LocalClient之于本地客戶端,
			他同樣實現NAME.Core與NAME.Client中定義的接口,
			但他的實現方式是發送網絡請求到Server。

			因爲LocalClient會涉及數據庫操作,
			故不能讓Browser依賴LocalClient

			注意與NAME.Client.Net區分清楚。
			- Client.Net是負責給一切客戶端(本地的,瀏覽器的)發請求 如登錄請求
			- RemoteClient是只給NAME.Browser用的, 是LocalClient的生態替代物
		]

		#H[NAME.Server][
			不含Web的平臺無關。
			引用以下程序集:
			#I[NAME.Core]
			#I[NAME.Biz]
			#I[NAME.Biz.Server]
			OutputType=Exe
			職責:
			服務端入口
			提供 HTTP 宿主、端點、中間件等,
			只做組裝 請求處理,
			直接調用Biz.Server的方法API,
			把Biz.Server的方法API包成網絡 API
		]

		#H[Avalonia/][
			Avalonia前端項目文件夾。
			本身是文件夾 而非程序集。
			其下有多個程序集

			#H[NAME.Ui][
				完全平臺無關。
				引用以下程序集:
				#I[NAME.Core]
				#I[NAME.Client]
				#I[NAME.Client.Net]
				平臺無關。
				職責: 界面與界面邏輯
				是Core與Client的接口的調用方 而非實現方。
			]

			#H[本地客戶端入口程序集][
				引用以下程序集:
				#I[NAME.Core]
				#I[NAME.Client]
				#I[NAME.Ui]
				#I[NAME.Biz]
				#I[NAME.Biz.LocalClient]

				OutputType=Exe

				以下程序集都屬于這一類:
				#I[NAME.Windows]
				#I[NAME.Android]
				#I[NAME.Linux]
				#I[...]
				但注意Browser不屬于這一類。
				職責: 作爲本地客戶端的編譯入口
				做DI裝配,
				實現Client的部分接口,
				實現特定平臺專有能力。
			]

			#H[NAME.Browser][
				可以調用瀏覽器上的API(如DOM, JS API等),
				故.Browser本身不算平臺無關的。
				要兼容Web平臺
				
				引用以下程序集:
				#I[NAME.Core]
				#I[NAME.Client]
				#I[NAME.Ui]
				#I[NAME.Biz.RemoteClient]
				OutputType=Exe

				Web客戶端的入口
			]
		]

		#H[Test/][
			用來放諸測試程序集的文件夾。
			本身不是程序集。
			
			排放方式和非測試的業務程序集對應。

			以下程序集 OutputType=Lib
			#I[NAME.Core.Test]
			#I[NAME.Biz.Test]
			#I[NAME.Biz.LocalClient.Test]
			#I[NAME.Biz.Server.Test]
			#I[NAME.Server.Test]
			#I[NAME.Ui.Test]


			以下程序集 OutputType=Exe
			#I[NAME.Test][
				作爲測試入口,
				引用其他程序集的測試用例
				本身不包含測試用例。
			]

			#I[NAME.Windows.Test][
				Windows客戶端的UI測試入口
			]
			#I[NAME.Android.Test]
			#I[NAME.Linux.Test]
		]

		#H[NAME.Scripts][
			放構建腳本 構建邏輯等。
			純構建期使用,
			運行時不依賴此程序集
		]
	]//~#H[程序集劃分]


]
