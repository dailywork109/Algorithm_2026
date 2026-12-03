int rows = 3;
int cols = 6;

int[][] grid;
int[][] dp;
int[][] prev;

int currentCol = 0;
boolean isFinished = false;
int[] bestPath;

void setup() {
  size(900, 620);
  textAlign(CENTER, CENTER);
  initProblem();
}

void initProblem() {
  grid = new int[rows][cols];
  dp = new int[cols][4];
  prev = new int[cols][4];
  bestPath = new int[cols];
  
  currentCol = 0;
  isFinished = false;
  
  for (int r = 0; r < rows; r++) {
    for (int c = 0; c < cols; c++) {
      grid[r][c] = int(random(-5, 15));
    }
  }
  
  for (int p = 0; p < 4; p++) {
    dp[0][p] = getPatternScore(0, p);
    prev[0][p] = -1;
  }
}

boolean hasPebble(int p, int r) {
  if (p == 0) return r == 0;
  if (p == 1) return r == 1;
  if (p == 2) return r == 2;
  if (p == 3) return (r == 0 || r == 2);
  return false;
}

boolean isCompatible(int prevP, int currP) {
  if (currP == 0) return (prevP == 1 || prevP == 2);
  if (currP == 1) return (prevP == 0 || prevP == 2 || prevP == 3);
  if (currP == 2) return (prevP == 0 || prevP == 1);
  if (currP == 3) return (prevP == 1);
  return false;
}

int getPatternScore(int col, int p) {
  int sum = 0;
  for (int r = 0; r < rows; r++) {
    if (hasPebble(p, r)) {
      sum += grid[r][col];
    }
  }
  return sum;
}

void nextStep() {
  if (isFinished) return;
  
  currentCol++;
  if (currentCol < cols) {
    for (int p = 0; p < 4; p++) {
      int maxPrevScore = -999999;
      int bestPrevPattern = -1;
      
      for (int q = 0; q < 4; q++) {
        if (isCompatible(q, p) && dp[currentCol - 1][q] > maxPrevScore) {
          maxPrevScore = dp[currentCol - 1][q];
          bestPrevPattern = q;
        }
      }
      
      dp[currentCol][p] = getPatternScore(currentCol, p) + maxPrevScore;
      prev[currentCol][p] = bestPrevPattern;
    }
  }
  
  if (currentCol == cols - 1) {
    isFinished = true;
    traceBestPath();
  }
}

void traceBestPath() {
  int maxTotal = -999999;
  int lastPattern = 0;
  
  for (int p = 0; p < 4; p++) {
    if (dp[cols - 1][p] > maxTotal) {
      maxTotal = dp[cols - 1][p];
      lastPattern = p;
    }
  }
  
  int currP = lastPattern;
  for (int c = cols - 1; c >= 0; c--) {
    bestPath[c] = currP;
    currP = prev[c][currP];
  }
}

void draw() {
  background(245);
  
  float startX = 120;
  float startY = 80;
  float cellW = 100;
  float cellH = 70;
  
  fill(30);
  textSize(18);
  if (!isFinished) {
    text("Click or SPACE: Next Column (" + (currentCol + 1) + " / " + cols + ")   |   R: Reset", width / 2, 35);
  } else {
    int finalScore = dp[cols - 1][bestPath[cols - 1]];
    fill(0, 120, 220);
    text("Finished! Max Score: " + finalScore + "   (Press R to Reset)", width / 2, 35);
  }
  
  for (int r = 0; r < rows; r++) {
    for (int c = 0; c < cols; c++) {
      float x = startX + c * cellW;
      float y = startY + r * cellH;
      
      if (c == currentCol && !isFinished) {
        fill(255, 250, 205);
      } else if (c <= currentCol) {
        fill(255);
      } else {
        fill(230);
      }
      
      stroke(150);
      strokeWeight(1.5);
      rect(x, y, cellW, cellH);
      
      if (isFinished && hasPebble(bestPath[c], r)) {
        fill(70, 160, 255, 180);
        noStroke();
        ellipse(x + cellW / 2, y + cellH / 2, cellH * 0.72, cellH * 0.72);
      }
      
      fill(20);
      textSize(20);
      text(grid[r][c], x + cellW / 2, y + cellH / 2);
    }
  }
  
  float dpStartY = startY + rows * cellH + 55;
  float dpCellH = 42;
  String[] patternNames = {"Pattern 1 (Row 1)", "Pattern 2 (Row 2)", "Pattern 3 (Row 3)", "Pattern 4 (Row 1,3)"};
  
  fill(50);
  textSize(16);
  text("DP Table (Max Cumulative Score per Pattern)", width / 2, dpStartY - 25);
  
  for (int p = 0; p < 4; p++) {
    fill(60);
    textSize(12);
    text(patternNames[p], startX - 60, dpStartY + p * dpCellH + dpCellH / 2);
    
    for (int c = 0; c < cols; c++) {
      float x = startX + c * cellW;
      float y = dpStartY + p * dpCellH;
      
      if (isFinished && bestPath[c] == p) {
        fill(100, 220, 140);
      } else if (c <= currentCol) {
        fill(255);
      } else {
        fill(235);
      }
      
      stroke(160);
      strokeWeight(1);
      rect(x, y, cellW, dpCellH);
      
      if (c <= currentCol) {
        fill(20);
        textSize(15);
        text(dp[c][p], x + cellW / 2, y + dpCellH / 2);
      }
    }
  }
}

void mousePressed() {
  nextStep();
}

void keyPressed() {
  if (key == ' ') {
    nextStep();
  } else if (key == 'r' || key == 'R') {
    initProblem();
  }
}
