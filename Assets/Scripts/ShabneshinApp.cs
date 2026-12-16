using System;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;
using UnityEngine.EventSystems;

public class ShabneshinApp : MonoBehaviour
{
    static readonly Color Ink = new Color32(22,25,49,255), Card = new Color32(42,47,82,255);
    static readonly Color Gold = new Color32(255,205,126,255), Cream = new Color32(255,245,226,255);
    static readonly Color Muted = new Color32(191,194,214,255), Coral = new Color32(244,112,111,255);
    static readonly Color Blue = new Color32(107,164,244,255), Mint = new Color32(103,205,164,255);
    static readonly Color Violet = new Color32(179,139,239,255);
    RectTransform page;
    int played, turn=1, tries;
    int[] cells = new int[9];
    bool finished;
    string answer, hint;
    Text feedback;
    int[] memoryDeck = new int[16];
    bool[] memoryMatched = new bool[16];
    bool[] memoryOpen = new bool[16];
    int memoryFirst = -1, memoryPairs;
    bool wordSolved;
    bool memoryBusy;
    Text memoryStatus;
    InputField[] familyInputs = new InputField[5];
    string familyLetter;
    Text familyFeedback;
    bool familyScored;
    int[] ludoProgress = { -1, -1, -1, -1 };
    readonly int[] ludoStarts = { 0, 6, 12, 18 };
    readonly Color[] ludoColors = { Coral, Blue, Mint, Violet };
    int ludoTurn, ludoDice;
    bool ludoRolled, ludoFinished;
    char[,] chess = new char[8,8];
    bool chessWhiteTurn;
    int chessSelectedRow=-1, chessSelectedCol=-1;
    Text chessStatus;
    bool chessFinished;
    int chessHalfmoveClock;
    Dictionary<string,int> chessRepetitions = new Dictionary<string,int>();
    int epRow=-1, epCol=-1;
    bool whiteKingMoved, blackKingMoved, whiteLeftRookMoved, whiteRightRookMoved, blackLeftRookMoved, blackRightRookMoved;
    static readonly int[,] LudoTrack = {
        {0,1},{0,2},{0,3},{0,4},{0,5},{0,6},
        {1,6},{2,6},{3,6},{4,6},{5,6},{6,6},
        {6,5},{6,4},{6,3},{6,2},{6,1},{6,0},
        {5,0},{4,0},{3,0},{2,0},{1,0},{0,0}
    };
    readonly string[] familyCategories = { "اسم", "فامیل", "شهر", "غذا", "حیوان" };
    readonly string[] familyLetters = { "ا","ب","پ","ت","ج","چ","د","ر","س","ش","ک","م","ن" };
    readonly string[] memoryIcons = { "🍉", "🌙", "⭐", "🎁", "❤️", "🍒", "🎈", "☀️" };
    readonly string[] words={"انار","هندوانه","شمع","برف","کتاب","آجیل"};
    readonly string[] hints={"میوه‌ای سرخ و دانه‌دانه","سبز از بیرون، سرخ از درون","روشنایی کوچک شب‌های بلند","دانه‌های سفید زمستان","با ورق زدنش سفر می‌کنی","خوراکی محبوب دورهمی"};
    readonly string[] dares={"یک خاطره خنده‌دار تعریف کن!","با صدای گوینده اخبار حرف بزن!","سه میوه با حرف «ا» نام ببر.","۱۰ ثانیه بدون خندیدن دوام بیار!","یک شعر کوتاه بخون.","از نفر کناری یک تعریف قشنگ بکن."};

    void Start(){Application.targetFrameRate=60;played=PlayerPrefs.GetInt("played",0);BuildUI();Home();}
    void BuildUI(){
        var go=new GameObject("Shabneshin Canvas",typeof(Canvas),typeof(CanvasScaler),typeof(GraphicRaycaster));
        var canvas=go.GetComponent<Canvas>();canvas.renderMode=RenderMode.ScreenSpaceOverlay;
        var scaler=go.GetComponent<CanvasScaler>();scaler.uiScaleMode=CanvasScaler.ScaleMode.ScaleWithScreenSize;scaler.referenceResolution=new Vector2(1080,1920);scaler.matchWidthOrHeight=.5f;
        if(FindObjectOfType<EventSystem>()==null)new GameObject("EventSystem",typeof(EventSystem),typeof(StandaloneInputModule));
        var bg=new GameObject("Night Background",typeof(Image));bg.transform.SetParent(go.transform,false);Stretch(bg.GetComponent<RectTransform>());bg.GetComponent<Image>().color=Ink;
        var scroll=new GameObject("Scroll",typeof(ScrollRect),typeof(Image),typeof(Mask));scroll.transform.SetParent(go.transform,false);
        var sr=scroll.GetComponent<RectTransform>();sr.anchorMin=Vector2.zero;sr.anchorMax=Vector2.one;sr.offsetMin=new Vector2(24,24);sr.offsetMax=new Vector2(-24,-24);
        scroll.GetComponent<Image>().color=new Color(1,1,1,.01f);scroll.GetComponent<Mask>().showMaskGraphic=false;
        var content=new GameObject("Page",typeof(RectTransform),typeof(VerticalLayoutGroup),typeof(ContentSizeFitter));content.transform.SetParent(scroll.transform,false);
        page=content.GetComponent<RectTransform>();page.anchorMin=new Vector2(0,1);page.anchorMax=new Vector2(1,1);page.pivot=new Vector2(.5f,1);
        var layout=content.GetComponent<VerticalLayoutGroup>();layout.padding=new RectOffset(12,12,16,36);layout.spacing=20;layout.childControlWidth=true;layout.childControlHeight=true;layout.childForceExpandWidth=true;layout.childForceExpandHeight=false;
        content.GetComponent<ContentSizeFitter>().verticalFit=ContentSizeFitter.FitMode.PreferredSize;
        var scrollRect=scroll.GetComponent<ScrollRect>();scrollRect.content=page;scrollRect.horizontal=false;scrollRect.vertical=true;
    }
    void Stretch(RectTransform r){r.anchorMin=Vector2.zero;r.anchorMax=Vector2.one;r.offsetMin=Vector2.zero;r.offsetMax=Vector2.zero;}
    void Clear(){for(int i=page.childCount-1;i>=0;i--)Destroy(page.GetChild(i).gameObject);}
    GameObject Box(string name,Color color,float height,Transform parent=null){
        var g=new GameObject(name,typeof(Image),typeof(LayoutElement));g.transform.SetParent(parent==null?page:parent,false);
        g.GetComponent<Image>().color=color;g.GetComponent<LayoutElement>().preferredHeight=height;return g;
    }
    Text Txt(string value,int size,Color color,Transform parent,TextAnchor anchor=TextAnchor.MiddleCenter){
        var g=new GameObject("Text",typeof(Text),typeof(LayoutElement));g.transform.SetParent(parent,false);
        var t=g.GetComponent<Text>();t.text=value;t.font=Resources.GetBuiltinResource<Font>("Arial.ttf");t.fontSize=size;t.color=color;t.alignment=anchor;
        t.horizontalOverflow=HorizontalWrapMode.Wrap;t.verticalOverflow=VerticalWrapMode.Overflow;
        g.GetComponent<LayoutElement>().minHeight=size*1.6f;return t;
    }
    void Hero(string title,string sub){
        var h=Box("Hero",new Color32(71,55,108,255),200);var v=h.AddComponent<VerticalLayoutGroup>();
        v.padding=new RectOffset(26,26,18,18);v.spacing=3;v.childAlignment=TextAnchor.MiddleRight;
        Txt(title,52,Gold,h.transform,TextAnchor.MiddleRight);Txt(sub,25,Cream,h.transform,TextAnchor.MiddleRight);
    }
    void Section(string title){Txt(title,34,Gold,page,TextAnchor.MiddleRight);}
    void GameCard(string icon,string title,string sub,Color accent,Action action){
        var c=Box("Game Card",Card,168);var row=c.AddComponent<HorizontalLayoutGroup>();row.padding=new RectOffset(20,20,16,16);row.spacing=18;row.childAlignment=TextAnchor.MiddleRight;row.childControlWidth=true;row.childControlHeight=true;row.childForceExpandWidth=false;row.childForceExpandHeight=true;
        var badge=new GameObject("Icon",typeof(Image),typeof(LayoutElement));badge.transform.SetParent(c.transform,false);badge.GetComponent<Image>().color=accent;badge.GetComponent<LayoutElement>().preferredWidth=132;
        var graphic=new GameObject("Vector Icon",typeof(RectTransform),typeof(MiniIcon));graphic.transform.SetParent(badge.transform,false);Stretch(graphic.GetComponent<RectTransform>());graphic.GetComponent<MiniIcon>().kind=icon;graphic.GetComponent<MiniIcon>().color=Color.white;
        var info=new GameObject("Info",typeof(RectTransform),typeof(VerticalLayoutGroup),typeof(LayoutElement));info.transform.SetParent(c.transform,false);info.GetComponent<LayoutElement>().flexibleWidth=1;
        var v=info.GetComponent<VerticalLayoutGroup>();v.childAlignment=TextAnchor.MiddleRight;v.spacing=1;
        Txt(title,34,Cream,info.transform,TextAnchor.MiddleRight);Txt(sub,23,Muted,info.transform,TextAnchor.MiddleRight);
        var b=c.AddComponent<Button>();b.targetGraphic=c.GetComponent<Image>();b.onClick.AddListener(()=>action());
    }
    void Action(string title,Action action,Color color){
        var g=Box("Button "+title,color,92);Txt(title,30,Color.white,g.transform);
        var b=g.AddComponent<Button>();b.targetGraphic=g.GetComponent<Image>();b.onClick.AddListener(()=>action());
    }
    void Back(){Action("⌂   خانه",Home,new Color32(67,73,116,255));}
    void Count(){played++;PlayerPrefs.SetInt("played",played);PlayerPrefs.Save();}
    void Home(){
        Clear();Hero("شب‌نشین  ✦","بازی‌های دورهمی؛ ساده، شاد، آفلاین");
        var stat=Box("Stats",new Color32(49,57,96,255),94);Txt("🎮   "+played+" بازی انجام‌شده      •      📵 بدون اینترنت",24,Cream,stat.transform);
        Section("بازی‌های دورهمی");
        GameCard("dice","منچ","۲ تا ۴ نفر • مهره و تاس",Coral,LudoStart);
        GameCard("tic","دوز","۲ نفر • رقابت سریع",Blue,TicStart);
        GameCard("chess","شطرنج","۲ نفر • صفحه ۸×۸",Mint,ChessStart);
        GameCard("pencil","اسم‌فامیل","۵ دسته • امتیازگیری",Violet,FamilyStart);
        Section("چالش‌های سریع");
        GameCard("search","حدس کلمه","سرنخ بگیر، جواب بده",new Color32(208,151,87,255),WordStart);
        GameCard("wheel","گردونه خنده","جرئت‌های بامزه",new Color32(203,105,145,255),WheelStart);
        GameCard("memory","حافظه تصویری","جفت‌های یکسان را پیدا کن",new Color32(91,177,170,255),MemoryStart);
        Txt("نسخه آزمایشی Unity • همه‌چیز روی همین دستگاه",20,Muted,page);
    }
    void Coming(string name){Clear();Hero(name,"در حال آماده‌سازی");Txt("🎨",100,Gold,page);Txt("گرافیک و مراحل این بازی در نسخه بعدی اضافه می‌شوند.",27,Cream,page);Back();}
    void TicStart(){Array.Clear(cells,0,9);turn=1;finished=false;DrawTic();}
    void DrawTic(){
        Clear();Hero("دوز  ⭕",finished?"بازی تمام شد":"نوبت بازیکن "+turn);
        var board=Box("Board",new Color32(48,54,92,255),590);var grid=board.AddComponent<GridLayoutGroup>();
        grid.padding=new RectOffset(18,18,18,18);grid.spacing=new Vector2(12,12);grid.constraint=GridLayoutGroup.Constraint.FixedColumnCount;grid.constraintCount=3;grid.cellSize=new Vector2(300,170);
        for(int i=0;i<9;i++){int n=i;var cell=new GameObject("Cell",typeof(Image),typeof(Button),typeof(LayoutElement));cell.transform.SetParent(board.transform,false);
            cell.GetComponent<Image>().color=new Color32(75,82,128,255);cell.GetComponent<LayoutElement>().preferredHeight=170;
            Txt(cells[i]==1?"×":cells[i]==2?"○":" ",78,cells[i]==1?Coral:Mint,cell.transform);
            var b=cell.GetComponent<Button>();b.targetGraphic=cell.GetComponent<Image>();b.onClick.AddListener(()=>TicMove(n));}
        Action("⟲   بازی دوباره",TicStart,new Color32(80,94,149,255));Back();
    }
    void TicMove(int n){
        if(finished||cells[n]!=0)return;cells[n]=turn;int[,] lines={{0,1,2},{3,4,5},{6,7,8},{0,3,6},{1,4,7},{2,5,8},{0,4,8},{2,4,6}};
        for(int i=0;i<8;i++)if(cells[lines[i,0]]!=0&&cells[lines[i,0]]==cells[lines[i,1]]&&cells[lines[i,1]]==cells[lines[i,2]]){finished=true;Count();DrawTic();Txt("🏆   برنده: بازیکن "+turn,32,Gold,page);return;}
        bool full=true;foreach(int x in cells)if(x==0)full=false;if(full){finished=true;Count();DrawTic();Txt("🤝   مساوی شد!",32,Gold,page);return;}
        turn=3-turn;DrawTic();
    }
    void WordStart(){
        int n=UnityEngine.Random.Range(0,words.Length);answer=words[n];hint=hints[n];tries=0;wordSolved=false;
        Clear();Hero("حدس کلمه  🔎","از روی سرنخ، کلمه را پیدا کن");
        var h=Box("Hint",new Color32(68,78,120,255),160);Txt("💡  "+hint,33,Cream,h.transform);
        var inputGo=new GameObject("Answer",typeof(Image),typeof(InputField),typeof(LayoutElement));inputGo.transform.SetParent(page,false);inputGo.GetComponent<Image>().color=Cream;inputGo.GetComponent<LayoutElement>().preferredHeight=100;
        var inputText=Txt("",32,Ink,inputGo.transform);
        inputText.rectTransform.anchorMin=Vector2.zero;inputText.rectTransform.anchorMax=Vector2.one;inputText.rectTransform.offsetMin=new Vector2(18,8);inputText.rectTransform.offsetMax=new Vector2(-18,-8);
        var input=inputGo.GetComponent<InputField>();input.textComponent=inputText;input.targetGraphic=inputGo.GetComponent<Image>();
        var placeholder=Txt("جوابت را بنویس…",25,Muted,inputGo.transform);
        placeholder.rectTransform.anchorMin=Vector2.zero;placeholder.rectTransform.anchorMax=Vector2.one;placeholder.rectTransform.offsetMin=new Vector2(18,8);placeholder.rectTransform.offsetMax=new Vector2(-18,-8);
        input.placeholder=placeholder;
        feedback=Txt("سه فرصت داری!",27,Gold,page);Action("بررسی جواب  ✓",()=>CheckWord(input),new Color32(78,145,120,255));Action("کلمه بعدی  ➜",WordStart,new Color32(82,98,155,255));Back();
    }
    void CheckWord(InputField input){
        if(wordSolved)return;
        tries++;
        if(input.text.Trim()==answer){wordSolved=true;feedback.text="🎉 آفرین! جواب درست بود: "+answer;Count();}
        else if(tries>=3){wordSolved=true;feedback.text="جواب: "+answer+" بود!";Count();}
        else feedback.text="فرصت باقی‌مانده: "+(3-tries);
    }


    InputField MakeInput(string placeholder)
    {
        var root=Box("Family Answer",Cream,88);
        var inputGo=root;
        var field=inputGo.AddComponent<InputField>();
        field.targetGraphic=inputGo.GetComponent<Image>();
        var text=Txt("",27,Ink,inputGo.transform,TextAnchor.MiddleRight);
        text.rectTransform.anchorMin=Vector2.zero;text.rectTransform.anchorMax=Vector2.one;
        text.rectTransform.offsetMin=new Vector2(18,6);text.rectTransform.offsetMax=new Vector2(-18,-6);
        var hintText=Txt(placeholder,24,new Color32(130,130,145,255),inputGo.transform,TextAnchor.MiddleRight);
        hintText.rectTransform.anchorMin=Vector2.zero;hintText.rectTransform.anchorMax=Vector2.one;
        hintText.rectTransform.offsetMin=new Vector2(18,6);hintText.rectTransform.offsetMax=new Vector2(-18,-6);
        field.textComponent=text;field.placeholder=hintText;field.lineType=InputField.LineType.SingleLine;
        return field;
    }
    void FamilyStart()
    {
        familyLetter=familyLetters[UnityEngine.Random.Range(0,familyLetters.Length)];
        familyScored=false;
        Clear();Hero("اسم‌فامیل  ✎","برای هر دسته یک جواب با حرف زیر بنویس");
        var letterBox=Box("Letter",new Color32(77,65,123,255),125);
        var letterLayout=letterBox.AddComponent<VerticalLayoutGroup>();
        letterLayout.padding=new RectOffset(12,12,8,8);letterLayout.spacing=0;
        letterLayout.childAlignment=TextAnchor.MiddleCenter;
        Txt("حرف این دور",23,Muted,letterBox.transform);
        Txt(familyLetter,58,Gold,letterBox.transform);
        for(int i=0;i<familyCategories.Length;i++)
        {
            Txt(familyCategories[i],25,Cream,page,TextAnchor.MiddleRight);
            familyInputs[i]=MakeInput(familyCategories[i]+" با حرف "+familyLetter);
        }
        familyFeedback=Txt("هر جواب درست: ۱۰ امتیاز",25,Gold,page);
        Action("ثبت جواب‌ها و محاسبه  ✓",FamilyScore,new Color32(78,145,120,255));
        Action("حرف جدید  ⟳",FamilyStart,new Color32(82,98,155,255));
        Back();
    }
    void FamilyScore()
    {
        if(familyScored)return;
        familyScored=true;
        int score=0,correct=0;
        string details="";
        for(int i=0;i<familyInputs.Length;i++)
        {
            string value=familyInputs[i].text.Trim();
            bool valid=value.Length>0&&value.StartsWith(familyLetter,StringComparison.Ordinal);
            if(valid){score+=10;correct++;}
            details+=familyCategories[i]+": "+(valid?"۱۰":"۰")+"  ";
        }
        Count();
        familyFeedback.text="🏆 امتیاز: "+score+" از ۵۰\n"+correct+" جواب با حرف درست بود.\n"+details;
    }



    void ChessStart()
    {
        chess=new char[8,8];
        string back="rnbqkbnr";
        for(int c=0;c<8;c++)
        {
            chess[0,c]=back[c];chess[1,c]='p';
            chess[6,c]='P';chess[7,c]=char.ToUpper(back[c]);
        }
        chessWhiteTurn=true;chessSelectedRow=-1;chessSelectedCol=-1;chessFinished=false;
        epRow=-1;epCol=-1;
        whiteKingMoved=blackKingMoved=whiteLeftRookMoved=whiteRightRookMoved=blackLeftRookMoved=blackRightRookMoved=false;
        chessHalfmoveClock=0;chessRepetitions.Clear();RecordChessPosition();
        DrawChess();
    }
    bool ChessWhite(char piece){return char.IsUpper(piece);}
    string ChessGlyph(char p)
    {
        switch(char.ToLower(p))
        {
            case 'k':return ChessWhite(p)?"♔":"♚";
            case 'q':return ChessWhite(p)?"♕":"♛";
            case 'r':return ChessWhite(p)?"♖":"♜";
            case 'b':return ChessWhite(p)?"♗":"♝";
            case 'n':return ChessWhite(p)?"♘":"♞";
            case 'p':return ChessWhite(p)?"♙":"♟";
        }
        return "";
    }
    void DrawChess()
    {
        Clear();
        Hero("شطرنج  ♟","دونفره • حرکت مهره‌ها روی یک دستگاه");
        chessStatus=Txt(chessFinished?"بازی تمام شد":(chessWhiteTurn?"نوبت سفید":"نوبت سیاه")+(ChessInCheck(chessWhiteTurn)?"  •  کیش!":""),29,chessWhiteTurn?Cream:Gold,page);
        var board=Box("Chess Board",new Color32(48,54,92,255),900);
        var grid=board.AddComponent<GridLayoutGroup>();
        grid.padding=new RectOffset(14,14,14,14);grid.spacing=new Vector2(3,3);
        grid.constraint=GridLayoutGroup.Constraint.FixedColumnCount;grid.constraintCount=8;
        grid.cellSize=new Vector2(112,105);grid.childAlignment=TextAnchor.MiddleCenter;
        for(int row=0;row<8;row++)for(int col=0;col<8;col++)
        {
            int rr=row,cc=col;
            var cell=new GameObject("Chess "+row+" "+col,typeof(Image),typeof(Button),typeof(LayoutElement));
            cell.transform.SetParent(board.transform,false);
            var img=cell.GetComponent<Image>();
            bool selected=row==chessSelectedRow&&col==chessSelectedCol;
            img.color=selected?new Color32(221,177,89,255):((row+col)%2==0?new Color32(221,211,190,255):new Color32(106,126,150,255));
            cell.GetComponent<LayoutElement>().preferredHeight=105;
            char piece=chess[row,col];
            if(piece!='\0')Txt(ChessGlyph(piece),piece>='A'&&piece<='Z'?54:52,piece>='A'&&piece<='Z'?new Color32(34,40,59,255):new Color32(248,245,232,255),cell.transform);
            else Txt(((row+col)%2==0?"·":" "),22,new Color32(100,105,125,255),cell.transform);
            var b=cell.GetComponent<Button>();b.targetGraphic=img;b.interactable=!chessFinished;
            b.onClick.AddListener(()=>ChessTap(rr,cc));
        }
        Action("شروع دوباره  ⟲",ChessStart,new Color32(80,94,149,255));
        Back();
    }

    void ChessTap(int row,int col)
    {
        if(chessFinished)return;
        char target=chess[row,col];
        if(chessSelectedRow<0)
        {
            if(target=='\0'||ChessWhite(target)!=chessWhiteTurn)return;
            chessSelectedRow=row;chessSelectedCol=col;DrawChess();return;
        }
        int sr=chessSelectedRow,sc=chessSelectedCol;
        char moving=chess[sr,sc];
        if(row==sr&&col==sc){chessSelectedRow=-1;chessSelectedCol=-1;DrawChess();return;}
        if(target!='\0'&&ChessWhite(target)==chessWhiteTurn)
        {
            chessSelectedRow=row;chessSelectedCol=col;DrawChess();return;
        }
        if(!ChessMoveValid(sr,sc,row,col,moving))return;
        bool white=ChessWhite(moving);
        bool castle=char.ToLower(moving)=='k'&&Math.Abs(col-sc)==2;
        bool enPassantCapture=char.ToLower(moving)=='p'&&col!=sc&&target=='\0'&&row==epRow&&col==epCol;
        bool pawnMove=char.ToLower(moving)=='p';
        bool capture=target!='\0'||enPassantCapture;
        if(target=='R'&&row==7&&col==0)whiteLeftRookMoved=true;
        if(target=='R'&&row==7&&col==7)whiteRightRookMoved=true;
        if(target=='r'&&row==0&&col==0)blackLeftRookMoved=true;
        if(target=='r'&&row==0&&col==7)blackRightRookMoved=true;
        if(char.ToLower(moving)=='p'&&col!=sc&&target=='\0'&&row==epRow&&col==epCol)
            chess[sr,col]='\0';
        if(castle)
        {
            int rookFrom=col>sc?7:0,rookTo=col>sc?col-1:col+1;
            chess[row,rookTo]=chess[row,rookFrom];chess[row,rookFrom]='\0';
            if(white){if(rookFrom==0)whiteLeftRookMoved=true;else whiteRightRookMoved=true;}
            else{if(rookFrom==0)blackLeftRookMoved=true;else blackRightRookMoved=true;}
        }
        if(char.ToLower(moving)=='k'){if(white)whiteKingMoved=true;else blackKingMoved=true;}
        if(char.ToLower(moving)=='r')
        {
            if(white&&sr==7&&sc==0)whiteLeftRookMoved=true;
            if(white&&sr==7&&sc==7)whiteRightRookMoved=true;
            if(!white&&sr==0&&sc==0)blackLeftRookMoved=true;
            if(!white&&sr==0&&sc==7)blackRightRookMoved=true;
        }
        epRow=-1;epCol=-1;
        if(char.ToLower(moving)=='p'&&Math.Abs(row-sr)==2){epRow=(row+sr)/2;epCol=col;}
        chess[row,col]=moving;chess[sr,sc]='\0';
        if(char.ToLower(moving)=='p'&&(row==0||row==7))chess[row,col]=white?'Q':'q';
        chessHalfmoveClock=(pawnMove||capture)?0:chessHalfmoveClock+1;
        chessSelectedRow=-1;chessSelectedCol=-1;
        chessWhiteTurn=!chessWhiteTurn;
        bool check=ChessInCheck(chessWhiteTurn);
        bool hasMove=ChessHasLegalMove(chessWhiteTurn);
        if(!hasMove)
        {
            chessFinished=true;Count();
            DrawChess();
            Txt(check?"🏆 کیش‌ومات! برنده: "+(white?"سفید":"سیاه"):"🤝 پات! بازی مساوی شد.",32,Gold,page);
            return;
        }
        RecordChessPosition();
        string drawReason="";
        if(chessHalfmoveClock>=100)drawReason="🤝 مساوی با قانون ۵۰ حرکت.";
        else if(chessRepetitions[ChessPositionKey()]>=3)drawReason="🤝 مساوی با تکرار سه‌بارهٔ وضعیت.";
        else if(ChessInsufficientMaterial())drawReason="🤝 مساوی؛ مهرهٔ کافی برای مات وجود ندارد.";
        if(drawReason!="")
        {
            chessFinished=true;Count();DrawChess();Txt(drawReason,30,Gold,page);return;
        }
        DrawChess();
    }
    bool ChessMoveValid(int sr,int sc,int tr,int tc,char piece)
    {
        if(sr<0||sr>7||sc<0||sc>7||tr<0||tr>7||tc<0||tc>7)return false;
        int dr=tr-sr,dc=tc-sc,adr=Math.Abs(dr),adc=Math.Abs(dc);
        char kind=char.ToLower(piece);
        if(piece=='\0'||(chess[tr,tc]!='\0'&&ChessWhite(chess[tr,tc])==ChessWhite(piece)))return false;
        if(dr==0&&dc==0)return false;
        bool pseudo=false;
        if(kind=='p')
        {
            int dir=ChessWhite(piece)?-1:1,home=ChessWhite(piece)?6:1;
            if(dc==0&&chess[tr,tc]=='\0')
                pseudo=dr==dir||(sr==home&&dr==2*dir&&chess[sr+dir,sc]=='\0');
            else if(adc==1&&dr==dir)
                pseudo=chess[tr,tc]!='\0'||(tr==epRow&&tc==epCol);
        }
        else if(kind=='n')pseudo=(adr==2&&adc==1)||(adr==1&&adc==2);
        else if(kind=='k')
        {
            pseudo=adr<=1&&adc<=1;
            if(dr==0&&adc==2)
            {
                bool white=ChessWhite(piece);int home=white?7:0;
                bool kingMoved=white?whiteKingMoved:blackKingMoved;
                bool rookMoved=white?(tc>sc?whiteRightRookMoved:whiteLeftRookMoved):(tc>sc?blackRightRookMoved:blackLeftRookMoved);
                int rookCol=tc>sc?7:0,step=tc>sc?1:-1;
                pseudo=sr==home&&sc==4&&tr==home&&!kingMoved&&!rookMoved&&
                    chess[home,rookCol]==(white?'R':'r');
                for(int c=sc+step;pseudo&&c!=rookCol;c+=step)if(chess[home,c]!='\0')pseudo=false;
                if(pseudo&&(ChessSquareAttacked(home,4,!white)||ChessSquareAttacked(home,4+step,!white)||ChessSquareAttacked(home,4+2*step,!white)))pseudo=false;
            }
        }
        else
        {
            bool straight=dr==0||dc==0,diagonal=adr==adc;
            if(kind=='r')pseudo=straight;
            if(kind=='b')pseudo=diagonal;
            if(kind=='q')pseudo=straight||diagonal;
            if(pseudo)
            {
                int stepR=Math.Sign(dr),stepC=Math.Sign(dc),r=sr+stepR,c=sc+stepC;
                while(r!=tr||c!=tc){if(chess[r,c]!='\0'){pseudo=false;break;}r+=stepR;c+=stepC;}
            }
        }
        if(!pseudo)return false;
        char captured=chess[tr,tc];
        char epCaptured='\0';
        if(kind=='p'&&sc!=tc&&captured=='\0'&&tr==epRow&&tc==epCol)
        {epCaptured=chess[sr,tc];chess[sr,tc]='\0';}
        chess[tr,tc]=piece;chess[sr,sc]='\0';
        bool safe=!ChessInCheck(ChessWhite(piece));
        chess[sr,sc]=piece;chess[tr,tc]=captured;
        if(epCaptured!='\0')chess[sr,tc]=epCaptured;
        return safe;
    }
    bool ChessInCheck(bool white)
    {
        int kr=-1,kc=-1;char king=white?'K':'k';
        for(int r=0;r<8;r++)for(int c=0;c<8;c++)if(chess[r,c]==king){kr=r;kc=c;}
        return kr<0||ChessSquareAttacked(kr,kc,!white);
    }
    bool ChessSquareAttacked(int row,int col,bool byWhite)
    {
        int pawnSourceRow=row+(byWhite?1:-1);
        for(int dc=-1;dc<=1;dc+=2)
        {
            int c=col+dc;
            if(pawnSourceRow>=0&&pawnSourceRow<8&&c>=0&&c<8&&chess[pawnSourceRow,c]==(byWhite?'P':'p'))return true;
        }
        for(int r=0;r<8;r++)for(int c=0;c<8;c++)
        {
            char p=chess[r,c];if(p=='\0'||ChessWhite(p)!=byWhite)continue;
            int dr=row-r,dc=col-c,adr=Math.Abs(dr),adc=Math.Abs(dc);
            char k=char.ToLower(p);
            if(k=='n'&&((adr==2&&adc==1)||(adr==1&&adc==2)))return true;
            if(k=='k'&&adr<=1&&adc<=1)return true;
            bool line=(dr==0||dc==0),diag=adr==adc;
            if((k=='q'&&(line||diag))||(k=='r'&&line)||(k=='b'&&diag))
            {
                int sr=Math.Sign(dr),sc=Math.Sign(dc),rr=r+sr,cc=c+sc;bool clear=true;
                while(rr!=row||cc!=col){if(chess[rr,cc]!='\0'){clear=false;break;}rr+=sr;cc+=sc;}
                if(clear)return true;
            }
        }
        return false;
    }
    bool ChessHasLegalMove(bool white)
    {
        for(int r=0;r<8;r++)for(int c=0;c<8;c++)
        {
            char p=chess[r,c];if(p=='\0'||ChessWhite(p)!=white)continue;
            for(int tr=0;tr<8;tr++)for(int tc=0;tc<8;tc++)
                if(ChessMoveValid(r,c,tr,tc,p))return true;
        }
        return false;
    }


    string ChessPositionKey()
    {
        string key="";
        for(int r=0;r<8;r++)for(int c=0;c<8;c++)key+=chess[r,c]=='\0'?'.':chess[r,c];
        key+=chessWhiteTurn?'w':'b';
        key+=whiteKingMoved?'1':'0';key+=blackKingMoved?'1':'0';
        key+=whiteLeftRookMoved?'1':'0';key+=whiteRightRookMoved?'1':'0';
        key+=blackLeftRookMoved?'1':'0';key+=blackRightRookMoved?'1':'0';
        key+=epRow.ToString()+","+epCol.ToString();
        return key;
    }
    void RecordChessPosition()
    {
        string key=ChessPositionKey();
        if(!chessRepetitions.ContainsKey(key))chessRepetitions[key]=0;
        chessRepetitions[key]++;
    }
    bool ChessInsufficientMaterial()
    {
        int bishops=0,knights=0,other=0;
        int bishopColor=-1;bool sameBishopColor=true;
        for(int r=0;r<8;r++)for(int c=0;c<8;c++)
        {
            char p=chess[r,c];if(p=='\0'||char.ToLower(p)=='k')continue;
            char kind=char.ToLower(p);
            if(kind=='b')
            {
                bishops++;int color=(r+c)%2;
                if(bishopColor<0)bishopColor=color;else if(bishopColor!=color)sameBishopColor=false;
            }
            else if(kind=='n')knights++;
            else other++;
        }
        if(other>0)return false;
        int minors=bishops+knights;
        if(minors<=1)return true;
        return knights==0&&sameBishopColor;
    }

    void LudoStart()
    {
        for(int i=0;i<4;i++)ludoProgress[i]=-1;
        ludoTurn=0;ludoDice=0;ludoRolled=false;ludoFinished=false;
        DrawLudo();
    }
    int LudoCellOwner(int cell)
    {
        for(int p=0;p<4;p++)
            if(ludoProgress[p]>=0&&ludoProgress[p]<24&&((ludoStarts[p]+ludoProgress[p])%24)==cell)return p;
        return -1;
    }
    void DrawLudo()
    {
        Clear();
        Hero("منچ  🎲","چهار نفره • نوبتی روی یک دستگاه");
        Txt("نوبت بازیکن "+(ludoTurn+1)+"  •  "+(ludoRolled?"تاس: "+ludoDice:"تاس را بینداز"),29,ludoColors[ludoTurn],page);
        var board=Box("Ludo Board",new Color32(48,54,92,255),760);
        var grid=board.AddComponent<GridLayoutGroup>();
        grid.padding=new RectOffset(14,14,14,14);grid.spacing=new Vector2(7,7);
        grid.constraint=GridLayoutGroup.Constraint.FixedColumnCount;grid.constraintCount=7;
        grid.cellSize=new Vector2(132,94);grid.childAlignment=TextAnchor.MiddleCenter;
        for(int i=0;i<49;i++)
        {
            int row=i/7,col=i%7,track=-1;
            for(int t=0;t<24;t++)if(LudoTrack[t,0]==row&&LudoTrack[t,1]==col){track=t;break;}
            var tile=new GameObject("Board Cell",typeof(Image),typeof(LayoutElement));
            tile.transform.SetParent(board.transform,false);
            var image=tile.GetComponent<Image>();
            image.color=track>=0?new Color32(218,222,239,255):
                ((row==3&&col==3)?new Color32(83,91,139,255):
                ((row<2&&col<2)?new Color32(112,67,86,255):
                (row<2&&col>4)?new Color32(58,91,139,255):
                (row>4&&col<2)?new Color32(57,112,91,255):
                (row>4&&col>4)?new Color32(103,77,145,255):new Color32(48,54,92,255)));
            tile.GetComponent<LayoutElement>().preferredHeight=94;
            if(track>=0)
            {
                int owner=LudoCellOwner(track);
                string mark=owner>=0?"●":(track==0?"▲":track==6?"◆":track==12?"▼":track==18?"◆":"·");
                Txt(mark,owner>=0?47:28,owner>=0?ludoColors[owner]:new Color32(105,111,143,255),tile.transform);
            }
            else if(row==3&&col==3)Txt("🏁",36,Gold,tile.transform);
            else if((row<2&&col<2)||(row<2&&col>4)||(row>4&&col<2)||(row>4&&col>4))
                Txt("●",28,new Color32(245,220,180,255),tile.transform);
        }
        var players=Box("Players",Card,180);
        var pl=players.AddComponent<VerticalLayoutGroup>();pl.padding=new RectOffset(12,12,8,8);pl.spacing=0;
        for(int p=0;p<4;p++)
        {
            string state=ludoProgress[p]<0?"در خانه":ludoProgress[p]>=24?"رسیده به پایان":"خانه "+(ludoProgress[p]+1);
            Txt("●  بازیکن "+(p+1)+"   •   "+state,ludoTurn==p?27:23,ludoColors[p],players.transform,TextAnchor.MiddleRight);
        }
        if(!ludoFinished)
        {
            if(!ludoRolled)Action("🎲   انداختن تاس",LudoRoll,new Color32(194,145,76,255));
            else Action("مهره را حرکت بده  ➜",LudoMove,new Color32(78,145,120,255));
        }
        Action("شروع دوباره  ⟲",LudoStart,new Color32(80,94,149,255));
        Back();
    }
    void LudoRoll()
    {
        if(ludoRolled||ludoFinished)return;
        ludoDice=UnityEngine.Random.Range(1,7);ludoRolled=true;
        bool canMove=ludoProgress[ludoTurn]>=0||ludoDice==6;
        if(!canMove)
        {
            ludoRolled=false;
            DrawLudo();
            StartCoroutine(LudoSkip());
            return;
        }
        DrawLudo();
    }
    System.Collections.IEnumerator LudoSkip()
    {
        yield return new WaitForSeconds(1.15f);
        ludoRolled=false;ludoTurn=(ludoTurn+1)%4;DrawLudo();
    }
    void LudoMove()
    {
        if(!ludoRolled)return;
        int p=ludoTurn;
        if(ludoProgress[p]<0)ludoProgress[p]=0;
        else ludoProgress[p]+=ludoDice;
        if(ludoProgress[p]>24)
        {
            ludoProgress[p]-=ludoDice;
            ludoRolled=false;
            ludoTurn=(ludoTurn+1)%4;
            DrawLudo();return;
        }
        if(ludoProgress[p]<24)
        {
            int cell=(ludoStarts[p]+ludoProgress[p])%24;
            bool safe=cell==0||cell==6||cell==12||cell==18;
            if(!safe)
                for(int other=0;other<4;other++)
                    if(other!=p&&ludoProgress[other]>=0&&ludoProgress[other]<24&&
                       ((ludoStarts[other]+ludoProgress[other])%24)==cell)
                        ludoProgress[other]=-1;
        }
        if(ludoProgress[p]>=24)
        {
            ludoFinished=true;Count();DrawLudo();
            Txt("🏆 بازیکن "+(p+1)+" برنده شد!",36,Gold,page);
            return;
        }
        bool extra=ludoDice==6;
        ludoRolled=false;
        if(!extra)ludoTurn=(ludoTurn+1)%4;
        DrawLudo();
    }

    void MemoryStart()
    {
        int[] deck=new int[16];
        for(int i=0;i<16;i++)deck[i]=i/2;
        for(int i=15;i>0;i--){int j=UnityEngine.Random.Range(0,i+1);int tmp=deck[i];deck[i]=deck[j];deck[j]=tmp;}
        Array.Copy(deck,memoryDeck,16);
        Array.Clear(memoryMatched,0,16);Array.Clear(memoryOpen,0,16);
        memoryFirst=-1;memoryPairs=0;memoryBusy=false;
        DrawMemory();
    }
    void DrawMemory()
    {
        Clear();Hero("حافظه تصویری  ✦","۸ جفت را پیدا کن؛ کارت‌ها را به خاطر بسپار!");
        memoryStatus=Txt("جفت‌های پیدا شده: "+memoryPairs+" / 8",28,Gold,page);
        var board=Box("Memory Board",new Color32(48,54,92,255),790);
        var grid=board.AddComponent<GridLayoutGroup>();
        grid.padding=new RectOffset(16,16,16,16);grid.spacing=new Vector2(12,12);
        grid.constraint=GridLayoutGroup.Constraint.FixedColumnCount;grid.constraintCount=4;
        grid.cellSize=new Vector2(222,174);grid.childAlignment=TextAnchor.MiddleCenter;
        for(int i=0;i<16;i++)
        {
            int index=i;
            var tile=new GameObject("Memory Tile "+i,typeof(Image),typeof(Button),typeof(LayoutElement));
            tile.transform.SetParent(board.transform,false);
            var image=tile.GetComponent<Image>();
            image.color=memoryMatched[i]?new Color32(57,119,105,255):memoryOpen[i]?new Color32(90,99,151,255):new Color32(74,82,130,255);
            tile.GetComponent<LayoutElement>().preferredHeight=174;
            if(memoryMatched[i]||memoryOpen[i])
                Txt(memoryIcons[memoryDeck[i]],58,Color.white,tile.transform);
            else
            {
                var icon=new GameObject("Card Mark",typeof(RectTransform),typeof(MiniIcon));
                icon.transform.SetParent(tile.transform,false);Stretch(icon.GetComponent<RectTransform>());
                icon.GetComponent<MiniIcon>().kind="memory";icon.GetComponent<MiniIcon>().color=Gold;
            }
            var button=tile.GetComponent<Button>();button.targetGraphic=image;
            button.interactable=!memoryMatched[i]&&!memoryOpen[i]&&!memoryBusy;
            button.onClick.AddListener(()=>MemoryFlip(index));
        }
        if(memoryPairs==8)Txt("🏆 عالی بود! همه جفت‌ها پیدا شدند.",30,Gold,page);
        Action("⟲   بازی دوباره",MemoryStart,new Color32(80,94,149,255));Back();
    }
    void MemoryFlip(int index)
    {
        if(memoryBusy||memoryMatched[index]||memoryOpen[index])return;
        memoryOpen[index]=true;
        if(memoryFirst<0){memoryFirst=index;DrawMemory();return;}
        int first=memoryFirst;memoryFirst=-1;
        if(memoryDeck[first]==memoryDeck[index])
        {
            memoryMatched[first]=true;memoryMatched[index]=true;memoryPairs++;
            if(memoryPairs==8)Count();
            DrawMemory();
        }
        else
        {
            memoryBusy=true;DrawMemory();
            StartCoroutine(HideMemoryPair(first,index));
        }
    }
    System.Collections.IEnumerator HideMemoryPair(int first,int second)
    {
        yield return new WaitForSeconds(.85f);
        memoryOpen[first]=false;memoryOpen[second]=false;memoryBusy=false;
        DrawMemory();
    }

    void WheelStart(){
        Clear();Hero("گردونه خنده  🎡","نوبت را به شانس بسپار!");
        var panel=Box("Challenge",new Color32(82,62,120,255),300);var result=Txt("✨\nآماده‌ای؟",42,Gold,panel.transform);
        Action("چرخاندن گردونه  ⟳",()=>{result.text="🎉\n"+dares[UnityEngine.Random.Range(0,dares.Length)];Count();},new Color32(194,104,145,255));Back();
    }
}


public class MiniIcon : Graphic
{
    public string kind="dice";
    void Quad(VertexHelper vh,Vector2 a,Vector2 b,Vector2 c,Vector2 d,Color col)
    {
        int n=vh.currentVertCount; vh.AddVert(a,col,Vector2.zero);vh.AddVert(b,col,Vector2.zero);vh.AddVert(c,col,Vector2.zero);vh.AddVert(d,col,Vector2.zero);
        vh.AddTriangle(n,n+1,n+2);vh.AddTriangle(n,n+2,n+3);
    }
    void Circle(VertexHelper vh,Vector2 center,float radius,Color col,bool ring=false,float inner=0)
    {
        const int steps=28;int start=vh.currentVertCount;
        for(int i=0;i<steps;i++){float a=i*Mathf.PI*2/steps;vh.AddVert(center+new Vector2(Mathf.Cos(a),Mathf.Sin(a))*radius,col,Vector2.zero);}
        if(!ring){vh.AddVert(center,col,Vector2.zero);int mid=vh.currentVertCount-1;for(int i=0;i<steps;i++)vh.AddTriangle(mid,start+i,start+(i+1)%steps);}
        else{
            int innerStart=vh.currentVertCount;
            for(int i=0;i<steps;i++){float a=i*Mathf.PI*2/steps;vh.AddVert(center+new Vector2(Mathf.Cos(a),Mathf.Sin(a))*inner,col,Vector2.zero);}
            for(int i=0;i<steps;i++){int j=(i+1)%steps;vh.AddTriangle(start+i,start+j,innerStart+j);vh.AddTriangle(start+i,innerStart+j,innerStart+i);}
        }
    }
    void Bar(VertexHelper vh,Vector2 a,Vector2 b,float width,Color col)
    {
        Vector2 d=(b-a).normalized*width*.5f,n=new Vector2(-d.y,d.x);Quad(vh,a-d-n,a+d-n,b+d+n,b-d+n,col);
    }
    protected override void OnPopulateMesh(VertexHelper vh)
    {
        vh.Clear();float s=Mathf.Min(rectTransform.rect.width,rectTransform.rect.height);float k=s/100f;
        Vector2 C=rectTransform.rect.center;
        Vector2 P(float x,float y)=>C+new Vector2(x*k,y*k);
        Color ink=color;
        if(kind=="dice"){
            Quad(vh,P(-34,-34),P(34,-34),P(34,34),P(-34,34),ink);
            Circle(vh,P(-18,-18),5*k, new Color32(80,87,130,255));Circle(vh,P(18,18),5*k,new Color32(80,87,130,255));Circle(vh,P(0,0),5*k,new Color32(80,87,130,255));
            Circle(vh,P(-18,18),5*k,new Color32(80,87,130,255));Circle(vh,P(18,-18),5*k,new Color32(80,87,130,255));
        }else if(kind=="tic"){
            for(int i=-1;i<=1;i+=2){Bar(vh,P(i*19,-34),P(i*19,34),5*k,ink);Bar(vh,P(-34,i*19),P(34,i*19),5*k,ink);}
            Circle(vh,P(-18,18),11*k,ink,true,7*k);Bar(vh,P(8,-28),P(28,-8),5*k,ink);Bar(vh,P(8,-8),P(28,-28),5*k,ink);
        }else if(kind=="chess"){
            Circle(vh,P(0,21),12*k,ink);Quad(vh,P(-8,8),P(8,8),P(18,-20),P(-18,-20),ink);Quad(vh,P(-25,-29),P(25,-29),P(30,-38),P(-30,-38),ink);
        }else if(kind=="pencil"){
            Bar(vh,P(-20,-23),P(22,19),15*k,ink);Bar(vh,P(22,19),P(31,28),15*k,ink);Bar(vh,P(-28,-31),P(-20,-23),15*k,ink);
        }else if(kind=="search"){
            Circle(vh,P(-7,8),25*k,ink,true,17*k);Bar(vh,P(12,-12),P(34,-34),9*k,ink);
        }else if(kind=="memory"){
            Quad(vh,P(-31,-31),P(-5,-31),P(-5,-5),P(-31,-5),ink);
            Quad(vh,P(5,-31),P(31,-31),P(31,-5),P(5,-5),ink);
            Quad(vh,P(-31,5),P(-5,5),P(-5,31),P(-31,31),ink);
            Quad(vh,P(5,5),P(31,5),P(31,31),P(5,31),ink);
        }else if(kind=="wheel"){
            Circle(vh,P(0,0),36*k,ink,true,29*k);Circle(vh,P(0,0),7*k,ink);
            for(int i=0;i<8;i++){float a=i*Mathf.PI/4;Bar(vh,P(Mathf.Cos(a)*9,Mathf.Sin(a)*9),P(Mathf.Cos(a)*28,Mathf.Sin(a)*28),3*k,ink);}
            Circle(vh,P(0,0),5*k,ink);
        }
    }
}
