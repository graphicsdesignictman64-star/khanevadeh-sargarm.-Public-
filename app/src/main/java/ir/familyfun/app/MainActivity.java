package ir.familyfun.app;

import android.app.Activity;
import android.os.Bundle;
import android.graphics.Color;
import android.graphics.Typeface;
import android.graphics.Canvas;
import android.graphics.Paint;
import android.graphics.RectF;
import android.graphics.drawable.GradientDrawable;
import android.view.Gravity;
import android.view.View;
import android.view.MotionEvent;
import android.widget.*;
import java.util.*;

public class MainActivity extends Activity {
    final int bg=Color.rgb(244,246,250), card=Color.rgb(255,255,255), gold=Color.rgb(255,177,92), cream=Color.rgb(34,43,66);
    LinearLayout root; Random random=new Random();
    int[] cells=new int[9]; int ticTurn=1; boolean ticOver=false;
    int[][] ludoPawn=new int[4][4]; int players=2, current=0, ludoDice=0; boolean ludoRolled=false;
    char[][] board=new char[8][8]; boolean whiteTurn=true; int selectedR=-1,selectedC=-1;
    String[] letters={"آ","ب","پ","ت","ج","چ","ح","خ","د","ر","ز","س","ش","ف","ک","گ","م","ن"};
    @Override public void onCreate(Bundle b){super.onCreate(b); home();}
    GradientDrawable shape(int color,int radius){GradientDrawable d=new GradientDrawable();d.setColor(color);d.setCornerRadius(radius);return d;}
    GradientDrawable gradient(int top,int bottom,int radius){GradientDrawable d=new GradientDrawable(GradientDrawable.Orientation.TOP_BOTTOM,new int[]{top,bottom});d.setCornerRadius(radius);d.setStroke(1,Color.argb(45,255,255,255));return d;}
    TextView text(String s,int size,int color){TextView t=new TextView(this);t.setText(s);t.setTextSize(size);t.setTextColor(color);t.setGravity(Gravity.CENTER);t.setTypeface(Typeface.create("sans-serif",Typeface.BOLD));t.setIncludeFontPadding(true);t.setLineSpacing(3,1.08f);t.setTextDirection(View.TEXT_DIRECTION_RTL);t.setPadding(12,12,12,12);return t;}
    Button btn(String s,Runnable r){Button b=new Button(this);b.setText(s);b.setTextColor(Color.WHITE);b.setTextSize(17);b.setAllCaps(false);b.setTypeface(Typeface.create("sans-serif",Typeface.BOLD));b.setIncludeFontPadding(true);b.setMinHeight(60);b.setPadding(16,12,16,12);b.setTextDirection(View.TEXT_DIRECTION_RTL);b.setElevation(3);b.setBackground(gradient(Color.rgb(75,91,145),Color.rgb(49,64,112),18));b.setOnClickListener(v->r.run());return b;}
    void base(String title){root=new LinearLayout(this);root.setOrientation(1);root.setPadding(16,16,16,28);root.setBackgroundColor(bg);ScrollView sc=new ScrollView(this);sc.setFillViewport(true);sc.addView(root);setContentView(sc);TextView heading=text(title,25,Color.WHITE);heading.setMinHeight(76);heading.setPadding(18,18,18,18);heading.setBackground(gradient(Color.rgb(49,64,112),Color.rgb(35,47,88),20));heading.setElevation(3);LinearLayout.LayoutParams hp=new LinearLayout.LayoutParams(-1,-2);hp.setMargins(0,0,0,16);root.addView(heading,hp);}
    void gap(){root.addView(new View(this),new LinearLayout.LayoutParams(1,10));}
    void addButton(String s,Runnable r){Button b=btn(s,r);LinearLayout.LayoutParams p=new LinearLayout.LayoutParams(-1,58);p.setMargins(0,7,0,7);root.addView(b,p);}
    void panel(String s){TextView t=text(s,15,cream);t.setMinHeight(52);t.setBackground(gradient(Color.WHITE,Color.rgb(237,240,247),16));t.setElevation(1);LinearLayout.LayoutParams p=new LinearLayout.LayoutParams(-1,-2);p.setMargins(0,5,0,9);root.addView(t,p);}
    void gameCard(LinearLayout parent,String icon,String name,String detail,int color,Runnable action){
        LinearLayout c=new LinearLayout(this);c.setOrientation(1);c.setGravity(Gravity.CENTER);c.setPadding(8,12,8,12);c.setBackground(gradient(Color.WHITE,Color.rgb(237,240,247),20));c.setElevation(3);
        View art=new GameArt(this,icon,color);LinearLayout.LayoutParams ap=new LinearLayout.LayoutParams(104,92);ap.setMargins(0,2,0,8);c.addView(art,ap);
        TextView title=text(name,18,Color.rgb(39,49,78));title.setMinHeight(42);c.addView(title);TextView sub=text(detail,13,Color.rgb(105,112,130));c.addView(sub);
        c.setOnClickListener(v->action.run());LinearLayout.LayoutParams cp=new LinearLayout.LayoutParams(0,-2,1);cp.setMargins(5,5,5,9);parent.addView(c,cp);
    }
    void home(){
        base("🌙  شب‌نشین");
        root.setPadding(16,16,16,30);
        root.setBackground(gradient(Color.rgb(19,25,48),Color.rgb(39,35,68),0));
        TextView brand=text("شب‌نشین",31,Color.rgb(255,220,157));
        brand.setGravity(Gravity.RIGHT|Gravity.CENTER_VERTICAL);
        brand.setPadding(8,8,8,2);
        root.addView(brand,new LinearLayout.LayoutParams(-1,58));
        TextView tagline=text("دورهمی از اینجا قشنگ‌تر می‌شه ✨\nبخند، رقابت کن، خاطره بساز!",17,Color.WHITE);
        tagline.setGravity(Gravity.RIGHT|Gravity.CENTER_VERTICAL);
        tagline.setMinHeight(92);
        tagline.setBackground(gradient(Color.rgb(102,72,126),Color.rgb(55,58,103),22));
        LinearLayout.LayoutParams tp=new LinearLayout.LayoutParams(-1,-2);tp.setMargins(0,4,0,16);root.addView(tagline,tp);
        int played=getPreferences(0).getInt("played",0);
        int best=getPreferences(0).getInt("best",0);
        LinearLayout stats=new LinearLayout(this);stats.setOrientation(0);
        TextView s1=text("🎮  "+played+"\nبازی انجام‌شده",14,Color.WHITE);
        TextView s2=text("🏆  "+best+"\nبهترین امتیاز",14,Color.WHITE);
        s1.setBackground(gradient(Color.rgb(55,67,103),Color.rgb(42,52,84),16));
        s2.setBackground(gradient(Color.rgb(55,67,103),Color.rgb(42,52,84),16));
        LinearLayout.LayoutParams st=new LinearLayout.LayoutParams(0,76,1);st.setMargins(3,0,3,12);stats.addView(s1,st);stats.addView(s2,st);root.addView(stats);
        TextView label=text("بازی‌های دورهمی",20,Color.rgb(255,220,157));label.setGravity(Gravity.RIGHT|Gravity.CENTER_VERTICAL);root.addView(label);
        LinearLayout row1=new LinearLayout(this);row1.setOrientation(0);
        gameCard(row1,"🎲","منچ","۲ تا ۴ نفر",Color.rgb(224,94,83),()->ludoSetup());
        gameCard(row1,"⭕","دوز","۲ نفر",Color.rgb(78,133,190),()->tic());root.addView(row1);
        LinearLayout row2=new LinearLayout(this);row2.setOrientation(0);
        gameCard(row2,"♟","شطرنج","۲ نفر",Color.rgb(79,142,111),()->chessStart());
        gameCard(row2,"✍","اسم‌فامیل","دورهمی",Color.rgb(160,112,180),()->nameFamily());root.addView(row2);
        TextView quick=text("چالش‌های سریع",20,Color.rgb(255,220,157));quick.setGravity(Gravity.RIGHT|Gravity.CENTER_VERTICAL);root.addView(quick);
        addButton("🧩  حدس کلمه  •  تک‌نفره و آفلاین",()->wordGuess());
        addButton("⚡  مسابقه سرعت عمل",()->speedQuiz());
        addButton("🎡  گردونه جرئت و خنده",()->partyWheel());
        TextView foot=text("بدون اینترنت • مناسب شب‌های دورهمی",13,Color.rgb(204,199,220));root.addView(foot);
    }
    void savePlayed(int score){android.content.SharedPreferences p=getPreferences(0);p.edit().putInt("played",p.getInt("played",0)+1).putInt("best",Math.max(p.getInt("best",0),score)).apply();}
    void wordGuess(){
        String[][] data={{"انار","میوه‌ای سرخ و دانه‌دانه، نماد شب یلدا"},{"هندوانه","میوه‌ای بزرگ و سبز با داخل قرمز"},{"شمع","روشنایی کوچک و گرم روی میز"},{"برف","دانه‌های سفید و سرد زمستانی"},{"کتاب","چیزی که با خواندنش سفر می‌کنی"}};
        int ix=random.nextInt(data.length);final int[] tries={0};
        base("🧩 حدس کلمه");
        panel("راهنما: "+data[ix][1]);
        EditText answer=new EditText(this);answer.setSingleLine(true);answer.setTextColor(cream);answer.setHint("حدست رو اینجا بنویس");answer.setGravity(Gravity.CENTER);answer.setTextSize(20);answer.setBackground(shape(Color.WHITE,16));root.addView(answer,new LinearLayout.LayoutParams(-1,58));
        TextView result=text("سه فرصت داری!",16,Color.WHITE);root.addView(result);
        addButton("بررسی جواب",()->{tries[0]++;String a=answer.getText().toString().trim();if(a.equals(data[ix][0])){savePlayed(Math.max(10,40-(tries[0]-1)*10));result.setText("🎉 آفرین! درست حدس زدی: "+data[ix][0]);}else if(tries[0]>=3){result.setText("جواب: "+data[ix][0]+" بود!");savePlayed(0);}else result.setText("این یکی نبود؛ "+(3-tries[0])+" فرصت دیگه داری.");});
        addButton("کلمه بعدی",()->wordGuess());addButton("خانه",()->home());
    }
    void speedQuiz(){
        String[] q={"کدام‌یک میوه شب یلداست؟","در دوز چند مهره برای هر بازیکن داریم؟","کدام فصل بعد از پاییز می‌آید؟"};
        String[][] opts={{"انار","خیار","هویج"},{"۳","۵","۹"},{"بهار","زمستان","تابستان"}};
        int[] correct={0,2,1};int ix=random.nextInt(q.length);
        base("⚡ مسابقه سرعت عمل");panel(q[ix]);
        TextView result=text("فقط یک جواب درسته؛ سریع انتخاب کن!",16,cream);root.addView(result);
        for(int i=0;i<3;i++){final int k=i;addButton(opts[ix][i],()->{boolean ok=k==correct[ix];result.setText(ok?"⚡ درست گفتی! امتیاز گرفتی.":"😄 این بار نه! جواب درست: "+opts[ix][correct[ix]]);savePlayed(ok?10:0);});}
        addButton("سؤال بعدی",()->speedQuiz());addButton("خانه",()->home());
    }
    void partyWheel(){
        String[] tasks={"با صدای گوینده اخبار حرف بزن!","یک خاطره خنده‌دار تعریف کن.","اسم سه میوه با «ا» بگو.","۱۰ ثانیه بدون خندیدن نگاه کن!","یک نفر را با تعریف بامزه خوشحال کن.","یک شعر کوتاه بخوان!"};
        base("🎡 گردونه دورهمی");
        TextView prize=text("نوبت کیه؟\nگردونه رو بچرخون!",21,Color.WHITE);prize.setMinHeight(170);prize.setBackground(gradient(Color.rgb(115,72,132),Color.rgb(62,68,119),24));root.addView(prize);
        addButton("چرخوندن گردونه 🎯",()->{prize.setText("🎉 چالش تو:\n"+tasks[random.nextInt(tasks.length)]);});
        addButton("خانه",()->home());
    }
    void tic(){Arrays.fill(cells,0);ticTurn=1;ticOver=false;drawTic();}
    void drawTic(){base("بازی دوز");panel(ticOver?"بازی تمام شد":"نوبت: "+(ticTurn==1?"❌ بازیکن اول":"⭕ بازیکن دوم"));for(int r=0;r<3;r++){LinearLayout row=new LinearLayout(this);for(int c=0;c<3;c++){final int ix=r*3+c;Button b=btn(cells[ix]==0?" ":cells[ix]==1?"❌":"⭕",()->ticMove(ix));b.setTextSize(28);row.addView(b,new LinearLayout.LayoutParams(0,88,1));}root.addView(row);}addButton("شروع دوباره",()->tic());addButton("بازگشت به خانه",()->home());}
    void ticMove(int i){if(ticOver||cells[i]!=0)return;cells[i]=ticTurn;int[][] w={{0,1,2},{3,4,5},{6,7,8},{0,3,6},{1,4,7},{2,5,8},{0,4,8},{2,4,6}};for(int[] a:w)if(cells[a[0]]!=0&&cells[a[0]]==cells[a[1]]&&cells[a[1]]==cells[a[2]]){ticOver=true;drawTic();panel("برنده: "+(ticTurn==1?"بازیکن اول ❌":"بازیکن دوم ⭕"));return;}if(!hasEmpty()){ticOver=true;drawTic();panel("بازی مساوی شد!");return;}ticTurn=3-ticTurn;drawTic();}
    boolean hasEmpty(){for(int x:cells)if(x==0)return true;return false;}
    void ludoSetup(){base("تنظیم بازی منچ");panel("تعداد بازیکنان را انتخاب کنید");for(int n=2;n<=4;n++){final int k=n;addButton(n+" بازیکن",()->ludoStart(k));}addButton("بازگشت",()->home());}
    String[] colors={"🔴","🟢","🔵","🟡"};
    void ludoStart(int n){players=n;for(int p=0;p<4;p++)Arrays.fill(ludoPawn[p],-1);current=0;ludoDice=0;ludoRolled=false;ludoDraw("نوبت بازیکن اول؛ تاس را بینداز");}
    int[] ludoStartIndex={0,13,26,39};
    int[] ludoColor={Color.rgb(220,65,65),Color.rgb(54,158,104),Color.rgb(64,124,210),Color.rgb(238,183,55)};
    String[] ludoNames={"قرمز","سبز","آبی","زرد"};
    boolean ludoSafe(int track){return track==0||track==8||track==13||track==21||track==26||track==34||track==39||track==47;}
    void ludoDraw(String msg){
        base("منچ خانوادگی");panel(msg);
        panel("نوبت "+ludoNames[current]+" • "+(ludoRolled?"تاس: "+ludoDice:""));
        LudoBoard boardView=new LudoBoard(this);
        LinearLayout.LayoutParams bp=new LinearLayout.LayoutParams(-1,380);bp.setMargins(0,4,0,8);root.addView(boardView,bp);
        LinearLayout status=new LinearLayout(this);status.setOrientation(0);
        for(int p=0;p<players;p++){int done=0;for(int x:ludoPawn[p])if(x==58)done++;
            TextView badge=text(colors[p]+" "+done+"/4",13,Color.WHITE);badge.setBackground(shape(ludoColor[p],18));
            LinearLayout.LayoutParams sp=new LinearLayout.LayoutParams(0,48,1);sp.setMargins(3,3,3,3);status.addView(badge,sp);}
        root.addView(status);
        if(!ludoRolled){DiceView dice=new DiceView(this);LinearLayout.LayoutParams dp=new LinearLayout.LayoutParams(132,104);dp.gravity=Gravity.CENTER;dp.setMargins(0,8,0,8);root.addView(dice,dp);
            dice.setOnClickListener(v->{ludoDice=random.nextInt(6)+1;ludoRolled=true;ludoDraw("تاس را لمس کردی؛ حالا مهرهٔ خودت را روی صفحه لمس کن");});}
        else{panel("مهرهٔ قابل حرکت خودت را مستقیماً روی صفحه لمس کن");boolean any=false;for(int i=0;i<4;i++)if(ludoCanMove(current,i,ludoDice))any=true;
            if(!any)addButton("رد کردن نوبت",()->ludoFinishTurn(false));}
        addButton("خانه",()->home());
    }
    String ludoPositionText(int pos){if(pos<0)return "در خانه";if(pos==58)return "رسیده به مقصد";if(pos>=52)return "مسیر پایانی "+(pos-51)+"/6";return "مسیر "+(pos+1)+"/52";}
    boolean ludoCanMove(int player,int token,int dice){
        int pos=ludoPawn[player][token];if(pos==58)return false;
        if(pos<0)return dice==6;
        return pos+dice<=58;
    }
    void ludoMove(int token){
        if(!ludoRolled||!ludoCanMove(current,token,ludoDice))return;
        int old=ludoPawn[current][token];
        if(old<0)ludoPawn[current][token]=0;else ludoPawn[current][token]+=ludoDice;
        boolean captured=false;
        int now=ludoPawn[current][token];
        if(now<52){
            int landing=(ludoStartIndex[current]+now)%52;
            if(!ludoSafe(landing)){
                for(int p=0;p<players;p++)if(p!=current)for(int t=0;t<4;t++){
                    int op=ludoPawn[p][t];
                    if(op>=0&&op<52&&(ludoStartIndex[p]+op)%52==landing){ludoPawn[p][t]=-1;captured=true;}
                }
            }
        }
        boolean won=true;for(int x:ludoPawn[current])if(x!=58)won=false;
        if(won){ludoRolled=false;ludoDraw("🏆 "+ludoNames[current]+" برنده شد! هر چهار مهره به مقصد رسیدند.");addButton("بازی جدید",()->ludoStart(players));return;}
        boolean six=ludoDice==6;
        ludoRolled=false;
        if(six){ludoDraw(captured?"مهره حریف را زدی! چون ۶ آوردی دوباره تاس بینداز.":"حرکت انجام شد؛ چون ۶ آوردی دوباره نوبت توست.");}
        else ludoFinishTurn(captured);
    }
    void ludoFinishTurn(boolean captured){
        current=(current+1)%players;
        ludoRolled=false;
        ludoDraw(captured?"💥 مهره حریف به خانه برگشت؛ نوبت "+ludoNames[current]:"نوبت "+ludoNames[current]+"؛ تاس را بینداز");
    }
    class DiceView extends View{
        Paint p=new Paint(3);
        DiceView(android.content.Context c){super(c);}
        @Override protected void onDraw(Canvas c){super.onDraw(c);float w=getWidth(),h=getHeight();
            p.setColor(Color.WHITE);p.setStyle(Paint.Style.FILL);c.drawRoundRect(new RectF(5,5,w-5,h-5),22,22,p);
            p.setColor(Color.rgb(58,75,119));p.setStyle(Paint.Style.STROKE);p.setStrokeWidth(3);c.drawRoundRect(new RectF(5,5,w-5,h-5),22,22,p);p.setStyle(Paint.Style.FILL);
            float[][] d={{.28f,.28f},{.72f,.28f},{.28f,.5f},{.72f,.5f},{.28f,.72f},{.72f,.72f},{.5f,.5f}};
            for(int i=0;i<7;i++){boolean show=ludoDice==0||ludoDice==6||ludoDice==5?true:ludoDice==1?i==6:ludoDice==2?i==0||i==5:ludoDice==3?i==0||i==6||i==5:ludoDice==4?i==0||i==1||i==4||i==5:false;
                if(show){p.setColor(Color.rgb(220,75,70));c.drawCircle(w*d[i][0],h*d[i][1],7,p);}}
            p.setColor(Color.rgb(58,75,119));p.setTextAlign(Paint.Align.CENTER);p.setTextSize(12);c.drawText(ludoDice==0?"برای تاس لمس کن":"عدد "+ludoDice,w/2,h-9,p);
        }
    }
    class LudoBoard extends View{
        Paint paint=new Paint(3);float cx,cy,ring;
        LudoBoard(android.content.Context c){super(c);setLayerType(View.LAYER_TYPE_SOFTWARE,null);}
        void circle(Canvas c,float x,float y,float r,int color){paint.setColor(color);paint.setStyle(Paint.Style.FILL);c.drawCircle(x,y,r,paint);}
        @Override protected void onDraw(Canvas c){
            super.onDraw(c);float size=Math.min(getWidth(),getHeight());cx=getWidth()/2f;cy=getHeight()/2f;ring=size*.39f;
            paint.setColor(Color.rgb(250,247,239));c.drawRoundRect(new RectF(3,3,getWidth()-3,getHeight()-3),24,24,paint);
            circle(c,cx,cy,ring+25,Color.rgb(226,224,216));
            for(int i=0;i<52;i++){double a=-Math.PI/2+i*Math.PI*2/52;float x=cx+(float)Math.cos(a)*ring,y=cy+(float)Math.sin(a)*ring;circle(c,x,y,8,ludoSafe(i)?Color.rgb(255,215,130):Color.WHITE);paint.setColor(Color.rgb(180,178,170));paint.setStyle(Paint.Style.STROKE);paint.setStrokeWidth(1);c.drawCircle(x,y,8,paint);paint.setStyle(Paint.Style.FILL);}
            for(int p=0;p<players;p++){
                double a=-Math.PI/2+ludoStartIndex[p]*Math.PI*2/52;float x=cx+(float)Math.cos(a)*ring,y=cy+(float)Math.sin(a)*ring;
                paint.setColor(ludoColor[p]);paint.setStyle(Paint.Style.STROKE);paint.setStrokeWidth(4);c.drawCircle(x,y,13,paint);paint.setStyle(Paint.Style.FILL);
                for(int t=0;t<4;t++){
                    int pos=ludoPawn[p][t];float px,py;
                    if(pos<0){double ha=-Math.PI/2+p*Math.PI/2;px=cx+(float)Math.cos(ha)*ring*.72f+(t%2)*13-6;py=cy+(float)Math.sin(ha)*ring*.72f+(t/2)*13-6;}
                    else if(pos<52){double pa=-Math.PI/2+(ludoStartIndex[p]+pos)*Math.PI*2/52;px=cx+(float)Math.cos(pa)*ring;py=cy+(float)Math.sin(pa)*ring;}
                    else{double ha=-Math.PI/2+p*Math.PI/2;float k=(58-pos)/7f;px=cx+(float)Math.cos(ha)*ring*k*.72f;py=cy+(float)Math.sin(ha)*ring*k*.72f;}
                    circle(c,px,py,7,ludoColor[p]);paint.setColor(Color.WHITE);paint.setStyle(Paint.Style.STROKE);paint.setStrokeWidth(1.5f);c.drawCircle(px,py,7,paint);paint.setStyle(Paint.Style.FILL);
                }
            }
            circle(c,cx,cy,25,Color.rgb(52,65,105));paint.setColor(Color.WHITE);paint.setTextAlign(Paint.Align.CENTER);paint.setTextSize(15);paint.setTypeface(Typeface.DEFAULT_BOLD);c.drawText("منچ",cx,cy+5,paint);
        }
        int[] tokenAt(float x,float y){
            float size=Math.min(getWidth(),getHeight()),centerX=getWidth()/2f,centerY=getHeight()/2f,rr=size*.39f;
            float best=Float.MAX_VALUE;int[] found=null;
            if(!ludoRolled)return null;
            for(int p=0;p<players;p++)if(p==current)for(int t=0;t<4;t++)if(ludoCanMove(p,t,ludoDice)){
                int pos=ludoPawn[p][t];float px,py;
                if(pos<0){double ha=-Math.PI/2+p*Math.PI/2;px=centerX+(float)Math.cos(ha)*rr*.72f+(t%2)*13-6;py=centerY+(float)Math.sin(ha)*rr*.72f+(t/2)*13-6;}
                else if(pos<52){double pa=-Math.PI/2+(ludoStartIndex[p]+pos)*Math.PI*2/52;px=centerX+(float)Math.cos(pa)*rr;py=centerY+(float)Math.sin(pa)*rr;}
                else{double ha=-Math.PI/2+p*Math.PI/2;float k=(58-pos)/7f;px=centerX+(float)Math.cos(ha)*rr*k*.72f;py=centerY+(float)Math.sin(ha)*rr*k*.72f;}
                float d=(float)Math.hypot(x-px,y-py);if(d<Math.max(25,size*.08f)&&d<best){best=d;found=new int[]{p,t};}
            }
            return found;
        }
        @Override public boolean onTouchEvent(MotionEvent e){
            if(e.getAction()==MotionEvent.ACTION_UP){int[] hit=tokenAt(e.getX(),e.getY());if(hit!=null){ludoMove(hit[1]);performClick();return true;}}
            return true;
        }
        @Override public boolean performClick(){super.performClick();return true;}
    }
    void nameFamily(){String letter=letters[random.nextInt(letters.length)];base("اسم‌فامیل");panel("حرف این دور: "+letter);String[] labels={"اسم","فامیل","شهر","غذا","حیوان","اشیا"};EditText[] fields=new EditText[labels.length];for(int i=0;i<labels.length;i++){root.addView(text(labels[i],15,cream));EditText e=new EditText(this);e.setSingleLine(true);e.setTextColor(cream);e.setHintTextColor(Color.LTGRAY);e.setHint("با حرف "+letter+" بنویس");e.setBackground(shape(card,12));fields[i]=e;root.addView(e,new LinearLayout.LayoutParams(-1,52));}gap();addButton("پایان دور و امتیازدهی",()->{int count=0;for(EditText e:fields)if(e.getText().toString().trim().length()>0)count++;panel("پاسخ‌های ثبت‌شده: "+count+" از ۶ • هر پاسخ معتبر ۱۰ امتیاز");});addButton("حرف بعدی",()->nameFamily());addButton("بازگشت به خانه",()->home());}
    void chessStart(){String[] a={"rnbqkbnr","pppppppp","........","........","........","........","PPPPPPPP","RNBQKBNR"};for(int r=0;r<8;r++)for(int c=0;c<8;c++)board[r][c]=a[r].charAt(c);whiteTurn=true;selectedR=selectedC=-1;chessDraw("نوبت سفید");}
    void chessDraw(String msg){base("شطرنج");panel(msg);for(int r=0;r<8;r++){LinearLayout row=new LinearLayout(this);for(int c=0;c<8;c++){final int rr=r,cc=c;TextView v=text(piece(board[r][c]),23,((r+c)%2==0)?bg:cream);v.setBackground(shape(((r+c)%2==0)?Color.rgb(220,205,172):Color.rgb(90,119,99),3));if(r==selectedR&&c==selectedC)v.setBackground(shape(gold,3));v.setOnClickListener(x->chessTap(rr,cc));row.addView(v,new LinearLayout.LayoutParams(0,42,1));}root.addView(row);}addButton("شروع دوباره",()->chessStart());addButton("بازگشت به خانه",()->home());}
    String piece(char p){switch(p){case 'K':return "♔";case 'Q':return "♕";case 'R':return "♖";case 'B':return "♗";case 'N':return "♘";case 'P':return "♙";case 'k':return "♚";case 'q':return "♛";case 'r':return "♜";case 'b':return "♝";case 'n':return "♞";case 'p':return "♟";default:return "";}}
    boolean isWhite(char p){return Character.isUpperCase(p);}
    void chessTap(int r,int c){char p=board[r][c];if(selectedR<0){if(p!='.'&&isWhite(p)==whiteTurn){selectedR=r;selectedC=c;chessDraw("مهره انتخاب شد؛ خانه مقصد را بزن");}return;}if(r==selectedR&&c==selectedC){selectedR=selectedC=-1;chessDraw("انتخاب لغو شد");return;}char from=board[selectedR][selectedC];if(p!='.'&&isWhite(p)==whiteTurn){selectedR=r;selectedC=c;chessDraw("مهره جدید انتخاب شد");return;}if(validMove(selectedR,selectedC,r,c,from)){board[r][c]=from;board[selectedR][selectedC]='.';selectedR=selectedC=-1;whiteTurn=!whiteTurn;chessDraw("حرکت ثبت شد؛ نوبت "+(whiteTurn?"سفید":"سیاه"));}else chessDraw("حرکت مجاز نیست؛ مقصد دیگری انتخاب کن");}
    boolean validMove(int r,int c,int tr,int tc,char p){int dr=tr-r,dc=tc-c;if(dr==0&&dc==0)return false;boolean w=isWhite(p);char dest=board[tr][tc];if(dest!='.'&&isWhite(dest)==w)return false;char q=Character.toLowerCase(p);int ar=Math.abs(dr),ac=Math.abs(dc);if(q=='p'){int dir=w?-1:1;if(dc==0&&dest=='.'&&dr==dir)return true;if(dc==0&&dest=='.'&&r==(w?6:1)&&dr==2*dir&&board[r+dir][c]=='.')return true;return ac==1&&dr==dir&&dest!='.';}if(q=='n')return ar*ac==2;if(q=='k')return ar<=1&&ac<=1;if(q=='r'&&!(dr==0||dc==0))return false;if(q=='b'&&ar!=ac)return false;if(q=='q'&&!(dr==0||dc==0||ar==ac))return false;if(q=='r'||q=='b'||q=='q'){int sr=Integer.signum(dr),sc=Integer.signum(dc),x=r+sr,y=c+sc;while(x!=tr||y!=tc){if(board[x][y]!='.')return false;x+=sr;y+=sc;}return true;}return false;}

    class GameArt extends View {
        final String kind; final int accent; final Paint p=new Paint(3);
        GameArt(android.content.Context c,String k,int a){super(c);kind=k;accent=a;}
        void fill(Canvas c,int color){p.setColor(color);p.setStyle(Paint.Style.FILL);}
        void stroke(Canvas c,int color,float w){p.setColor(color);p.setStyle(Paint.Style.STROKE);p.setStrokeWidth(w);p.setStrokeCap(Paint.Cap.ROUND);}
        @Override protected void onDraw(Canvas canvas){
            super.onDraw(canvas);canvas.save();float scale=Math.min(getWidth(),getHeight())/100f;canvas.translate((getWidth()-100*scale)/2,(getHeight()-100*scale)/2);canvas.scale(scale,scale);
            fill(canvas,Color.rgb(247,241,231));canvas.drawRoundRect(new RectF(2,2,98,98),22,22,p);
            if(kind.equals("🎲")){
                int[] cs={Color.rgb(226,83,75),Color.rgb(77,164,119),Color.rgb(83,137,211),Color.rgb(242,190,69)};
                for(int i=0;i<4;i++){fill(canvas,cs[i]);float x=(i%2)*43+7,y=(i/2)*43+7;canvas.drawRoundRect(new RectF(x,y,x+39,y+39),9,9,p);fill(canvas,Color.WHITE);canvas.drawCircle(x+19.5f,y+19.5f,4,p);}
                fill(canvas,Color.WHITE);canvas.drawCircle(50,50,13,p);fill(canvas,Color.rgb(64,75,105));canvas.drawCircle(50,50,5,p);
            } else if(kind.equals("⭕")){
                stroke(canvas,Color.rgb(73,119,190),5);canvas.drawLine(35,18,35,82,p);canvas.drawLine(65,18,65,82,p);canvas.drawLine(18,35,82,35,p);canvas.drawLine(18,65,82,65,p);
                stroke(canvas,Color.rgb(226,91,84),5);canvas.drawCircle(50,50,12,p);stroke(canvas,Color.rgb(73,119,190),5);canvas.drawLine(20,20,30,30,p);canvas.drawLine(30,20,20,30,p);
            } else if(kind.equals("♟")){
                for(int r=0;r<4;r++)for(int col=0;col<4;col++){fill(canvas,((r+col)%2==0)?Color.rgb(237,222,190):Color.rgb(91,124,101));canvas.drawRect(12+col*19,12+r*19,31+col*19,31+r*19,p);}
                fill(canvas,Color.WHITE);canvas.drawCircle(50,48,10,p);canvas.drawRoundRect(new RectF(38,57,62,72),5,5,p);stroke(canvas,Color.rgb(44,57,52),2);canvas.drawCircle(50,48,10,p);canvas.drawRoundRect(new RectF(38,57,62,72),5,5,p);
            } else {
                fill(canvas,Color.WHITE);canvas.drawRoundRect(new RectF(18,10,80,89),7,7,p);stroke(canvas,Color.rgb(207,190,164),2);canvas.drawRoundRect(new RectF(18,10,80,89),7,7,p);
                stroke(canvas,accent,3);for(int y=34;y<78;y+=14)canvas.drawLine(29,y,68,y,p);
                fill(canvas,Color.rgb(255,190,91));canvas.save();canvas.rotate(38,73,28);canvas.drawRoundRect(new RectF(68,13,78,49),4,4,p);fill(canvas,Color.rgb(66,78,108));canvas.drawRect(68,13,78,19,p);canvas.restore();
            }
            canvas.restore();
        }
    }

}

