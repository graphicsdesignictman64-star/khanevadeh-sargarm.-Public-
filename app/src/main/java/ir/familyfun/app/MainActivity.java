package ir.familyfun.app;

import android.app.Activity;
import android.os.Bundle;
import android.graphics.Color;
import android.graphics.Typeface;
import android.graphics.drawable.GradientDrawable;
import android.view.Gravity;
import android.view.View;
import android.widget.*;
import java.util.*;

public class MainActivity extends Activity {
    final int bg=Color.rgb(17,34,31), card=Color.rgb(30,55,49), gold=Color.rgb(244,190,92), cream=Color.rgb(250,246,232);
    LinearLayout root; Random random=new Random();
    int[] cells=new int[9]; int ticTurn=1; boolean ticOver=false;
    int[] pawn=new int[4]; int players=2, current=0;
    char[][] board=new char[8][8]; boolean whiteTurn=true; int selectedR=-1,selectedC=-1;
    String[] letters={"آ","ب","پ","ت","ج","چ","ح","خ","د","ر","ز","س","ش","ف","ک","گ","م","ن"};
    @Override public void onCreate(Bundle b){super.onCreate(b); home();}
    GradientDrawable shape(int color,int radius){GradientDrawable d=new GradientDrawable();d.setColor(color);d.setCornerRadius(radius);return d;}
    GradientDrawable gradient(int top,int bottom,int radius){GradientDrawable d=new GradientDrawable(GradientDrawable.Orientation.TOP_BOTTOM,new int[]{top,bottom});d.setCornerRadius(radius);d.setStroke(1,Color.argb(45,255,255,255));return d;}
    TextView text(String s,int size,int color){TextView t=new TextView(this);t.setText(s);t.setTextSize(size);t.setTextColor(color);t.setGravity(Gravity.CENTER);t.setTypeface(Typeface.DEFAULT,Typeface.BOLD);t.setPadding(10,10,10,10);return t;}
    Button btn(String s,Runnable r){Button b=new Button(this);b.setText(s);b.setTextColor(bg);b.setTextSize(17);b.setAllCaps(false);b.setTypeface(Typeface.DEFAULT,Typeface.BOLD);b.setElevation(5);b.setBackground(gradient(Color.rgb(255,218,139),gold,22));b.setOnClickListener(v->r.run());return b;}
    void base(String title){root=new LinearLayout(this);root.setOrientation(1);root.setPadding(16,14,16,22);root.setBackground(gradient(Color.rgb(24,49,45),bg,0));ScrollView sc=new ScrollView(this);sc.setFillViewport(true);sc.addView(root);setContentView(sc);TextView heading=text(title,25,gold);heading.setPadding(12,18,12,18);heading.setBackground(gradient(Color.rgb(43,78,67),Color.rgb(27,52,47),24));heading.setElevation(4);LinearLayout.LayoutParams hp=new LinearLayout.LayoutParams(-1,-2);hp.setMargins(0,0,0,14);root.addView(heading,hp);}
    void gap(){root.addView(new View(this),new LinearLayout.LayoutParams(1,10));}
    void addButton(String s,Runnable r){Button b=btn(s,r);LinearLayout.LayoutParams p=new LinearLayout.LayoutParams(-1,58);p.setMargins(0,7,0,7);root.addView(b,p);}
    void panel(String s){TextView t=text(s,16,cream);t.setMinHeight(54);t.setBackground(gradient(Color.rgb(43,70,62),card,18));t.setElevation(2);LinearLayout.LayoutParams p=new LinearLayout.LayoutParams(-1,-2);p.setMargins(0,5,0,9);root.addView(t,p);}
    void home(){base("✦ خانواده سرگرم ✦");TextView hero=text("🎉\nدورهمی، خنده و رقابت!\n\nچهار بازی برای لحظه‌های شاد کنار خانواده",19,cream);hero.setMinHeight(156);hero.setBackground(gradient(Color.rgb(65,105,82),Color.rgb(35,69,60),26));hero.setElevation(5);LinearLayout.LayoutParams h=new LinearLayout.LayoutParams(-1,-2);h.setMargins(0,0,0,16);root.addView(hero,h);panel("🎮 یکی از بازی‌ها را انتخاب کن");addButton("🎲   منچ خانوادگی",()->ludoSetup());addButton("⭕   دوز دونفره",()->tic());addButton("♟   شطرنج",()->chessStart());addButton("📝   اسم‌فامیل",()->nameFamily());gap();panel("🌟 نسخه آزمایشی ۰٫۳  •  بازی آفلاین روی یک گوشی");}
    void tic(){Arrays.fill(cells,0);ticTurn=1;ticOver=false;drawTic();}
    void drawTic(){base("بازی دوز");panel(ticOver?"بازی تمام شد":"نوبت: "+(ticTurn==1?"❌ بازیکن اول":"⭕ بازیکن دوم"));for(int r=0;r<3;r++){LinearLayout row=new LinearLayout(this);for(int c=0;c<3;c++){final int ix=r*3+c;Button b=btn(cells[ix]==0?" ":cells[ix]==1?"❌":"⭕",()->ticMove(ix));b.setTextSize(28);row.addView(b,new LinearLayout.LayoutParams(0,88,1));}root.addView(row);}addButton("شروع دوباره",()->tic());addButton("بازگشت به خانه",()->home());}
    void ticMove(int i){if(ticOver||cells[i]!=0)return;cells[i]=ticTurn;int[][] w={{0,1,2},{3,4,5},{6,7,8},{0,3,6},{1,4,7},{2,5,8},{0,4,8},{2,4,6}};for(int[] a:w)if(cells[a[0]]!=0&&cells[a[0]]==cells[a[1]]&&cells[a[1]]==cells[a[2]]){ticOver=true;drawTic();panel("برنده: "+(ticTurn==1?"بازیکن اول ❌":"بازیکن دوم ⭕"));return;}if(!hasEmpty()){ticOver=true;drawTic();panel("بازی مساوی شد!");return;}ticTurn=3-ticTurn;drawTic();}
    boolean hasEmpty(){for(int x:cells)if(x==0)return true;return false;}
    void ludoSetup(){base("تنظیم بازی منچ");panel("تعداد بازیکنان را انتخاب کنید");for(int n=2;n<=4;n++){final int k=n;addButton(n+" بازیکن",()->ludoStart(k));}addButton("بازگشت",()->home());}
    String[] colors={"🔴","🟢","🔵","🟡"};
    void ludoStart(int n){players=n;Arrays.fill(pawn,0);current=0;ludoDraw("تاس را بیندازید");}
    void ludoDraw(String msg){base("منچ خانوادگی");panel(msg);for(int i=0;i<players;i++)panel(colors[i]+" بازیکن "+(i+1)+" • خانه "+pawn[i]+"/30");panel("نوبت بازیکن "+(current+1)+" "+colors[current]);addButton("🎲 انداختن تاس",()->{int dice=random.nextInt(6)+1;if(pawn[current]==0&&dice!=6){current=(current+1)%players;ludoDraw("عدد "+dice+" آمد؛ برای شروع باید ۶ بیاوری.");}else{pawn[current]=Math.min(30,pawn[current]+dice);if(pawn[current]>=30){ludoDraw("🏆 بازیکن "+(current+1)+" برنده شد!");addButton("بازی جدید",()->ludoStart(players));return;}current=(current+1)%players;ludoDraw("عدد تاس: "+dice);}});addButton("بازگشت به خانه",()->home());}
    void nameFamily(){String letter=letters[random.nextInt(letters.length)];base("اسم‌فامیل");panel("حرف این دور: "+letter);String[] labels={"اسم","فامیل","شهر","غذا","حیوان","اشیا"};EditText[] fields=new EditText[labels.length];for(int i=0;i<labels.length;i++){root.addView(text(labels[i],15,cream));EditText e=new EditText(this);e.setSingleLine(true);e.setTextColor(cream);e.setHintTextColor(Color.LTGRAY);e.setHint("با حرف "+letter+" بنویس");e.setBackground(shape(card,12));fields[i]=e;root.addView(e,new LinearLayout.LayoutParams(-1,52));}gap();addButton("پایان دور و امتیازدهی",()->{int count=0;for(EditText e:fields)if(e.getText().toString().trim().length()>0)count++;panel("پاسخ‌های ثبت‌شده: "+count+" از ۶ • هر پاسخ معتبر ۱۰ امتیاز");});addButton("حرف بعدی",()->nameFamily());addButton("بازگشت به خانه",()->home());}
    void chessStart(){String[] a={"rnbqkbnr","pppppppp","........","........","........","........","PPPPPPPP","RNBQKBNR"};for(int r=0;r<8;r++)for(int c=0;c<8;c++)board[r][c]=a[r].charAt(c);whiteTurn=true;selectedR=selectedC=-1;chessDraw("نوبت سفید");}
    void chessDraw(String msg){base("شطرنج");panel(msg);for(int r=0;r<8;r++){LinearLayout row=new LinearLayout(this);for(int c=0;c<8;c++){final int rr=r,cc=c;TextView v=text(piece(board[r][c]),23,((r+c)%2==0)?bg:cream);v.setBackground(shape(((r+c)%2==0)?Color.rgb(220,205,172):Color.rgb(90,119,99),3));if(r==selectedR&&c==selectedC)v.setBackground(shape(gold,3));v.setOnClickListener(x->chessTap(rr,cc));row.addView(v,new LinearLayout.LayoutParams(0,42,1));}root.addView(row);}addButton("شروع دوباره",()->chessStart());addButton("بازگشت به خانه",()->home());}
    String piece(char p){switch(p){case 'K':return "♔";case 'Q':return "♕";case 'R':return "♖";case 'B':return "♗";case 'N':return "♘";case 'P':return "♙";case 'k':return "♚";case 'q':return "♛";case 'r':return "♜";case 'b':return "♝";case 'n':return "♞";case 'p':return "♟";default:return "";}}
    boolean isWhite(char p){return Character.isUpperCase(p);}
    void chessTap(int r,int c){char p=board[r][c];if(selectedR<0){if(p!='.'&&isWhite(p)==whiteTurn){selectedR=r;selectedC=c;chessDraw("مهره انتخاب شد؛ خانه مقصد را بزن");}return;}if(r==selectedR&&c==selectedC){selectedR=selectedC=-1;chessDraw("انتخاب لغو شد");return;}char from=board[selectedR][selectedC];if(p!='.'&&isWhite(p)==whiteTurn){selectedR=r;selectedC=c;chessDraw("مهره جدید انتخاب شد");return;}if(validMove(selectedR,selectedC,r,c,from)){board[r][c]=from;board[selectedR][selectedC]='.';selectedR=selectedC=-1;whiteTurn=!whiteTurn;chessDraw("حرکت ثبت شد؛ نوبت "+(whiteTurn?"سفید":"سیاه"));}else chessDraw("حرکت مجاز نیست؛ مقصد دیگری انتخاب کن");}
    boolean validMove(int r,int c,int tr,int tc,char p){int dr=tr-r,dc=tc-c;if(dr==0&&dc==0)return false;boolean w=isWhite(p);char dest=board[tr][tc];if(dest!='.'&&isWhite(dest)==w)return false;char q=Character.toLowerCase(p);int ar=Math.abs(dr),ac=Math.abs(dc);if(q=='p'){int dir=w?-1:1;if(dc==0&&dest=='.'&&dr==dir)return true;if(dc==0&&dest=='.'&&r==(w?6:1)&&dr==2*dir&&board[r+dir][c]=='.')return true;return ac==1&&dr==dir&&dest!='.';}if(q=='n')return ar*ac==2;if(q=='k')return ar<=1&&ac<=1;if(q=='r'&&!(dr==0||dc==0))return false;if(q=='b'&&ar!=ac)return false;if(q=='q'&&!(dr==0||dc==0||ar==ac))return false;if(q=='r'||q=='b'||q=='q'){int sr=Integer.signum(dr),sc=Integer.signum(dc),x=r+sr,y=c+sc;while(x!=tr||y!=tc){if(board[x][y]!='.')return false;x+=sr;y+=sc;}return true;}return false;}
}
