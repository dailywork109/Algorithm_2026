int numNodes = 7;
int numEdges = 11;

// 정점 좌표
float[] nodeX;
float[] nodeY;

// 간선 정보 [간선 인덱스][0: 시작정점, 1: 끝정점, 2: 가중치]
int[][] edges;
// 간선 상태: 0 = 미확인, 1 = MST 선택됨(초록), 2 = 사이클 발생으로 버려짐(빨강)
int[] edgeState;

// Union-Find 부모 배열
int[] parent;

int currentStep = 0;
int totalWeight = 0;
int selectedCount = 0;
boolean isFinished = false;
String statusMsg = "";

void setup() {
  size(900, 620);
  textAlign(CENTER, CENTER);
  initGraph();
}

void initGraph() {
  nodeX = new float[numNodes];
  nodeY = new float[numNodes];
  edges = new int[numEdges][3];
  edgeState = new int[numEdges];
  parent = new int[numNodes];
  
  // 7개 정점의 화면 배치 좌표
  nodeX[0] = 160; nodeY[0] = 310;
  nodeX[1] = 310; nodeY[1] = 150;
  nodeX[2] = 310; nodeY[2] = 470;
  nodeX[3] = 480; nodeY[3] = 310;
  nodeX[4] = 630; nodeY[4] = 150;
  nodeX[5] = 630; nodeY[5] = 470;
  nodeX[6] = 770; nodeY[6] = 310;
  
  // 무작위 가중치(1~20)를 가진 11개 간선 정의
  int[][] rawEdges = {
    {0, 1}, {0, 2}, {1, 2}, {1, 3}, {1, 4},
    {2, 3}, {2, 5}, {3, 4}, {3, 5}, {4, 6}, {5, 6}
  };
  
  for (int i = 0; i < numEdges; i++) {
    edges[i][0] = rawEdges[i][0];
    edges[i][1] = rawEdges[i][1];
    edges[i][2] = int(random(1, 20));
    edgeState[i] = 0;
  }
  
  // 가중치 기준 오름차순 정렬 (버블 정렬)
  for (int i = 0; i < numEdges - 1; i++) {
    for (int j = 0; j < numEdges - 1 - i; j++) {
      if (edges[j][2] > edges[j + 1][2]) {
        int[] temp = edges[j];
        edges[j] = edges[j + 1];
        edges[j + 1] = temp;
      }
    }
  }
  
  // Union-Find 초기화
  for (int i = 0; i < numNodes; i++) {
    parent[i] = i;
  }
  
  currentStep = 0;
  totalWeight = 0;
  selectedCount = 0;
  isFinished = false;
  statusMsg = "Click or SPACE: Check next smallest edge   |   R: New Weights";
}

// Union-Find: 루트 노드 찾기
int findRoot(int x) {
  while (parent[x] != x) {
    x = parent[x];
  }
  return x;
}

// Union-Find: 두 집합 합치기 (사이클이면 false 반환)
boolean unionNodes(int a, int b) {
  int rootA = findRoot(a);
  int rootB = findRoot(b);
  if (rootA == rootB) {
    return false; // 이미 같은 집합 -> 사이클 발생
  }
  parent[rootB] = rootA;
  return true;
}

void nextStep() {
  if (isFinished) return;
  
  if (currentStep < numEdges && selectedCount < numNodes - 1) {
    int u = edges[currentStep][0];
    int v = edges[currentStep][1];
    int w = edges[currentStep][2];
    
    if (unionNodes(u, v)) {
      edgeState[currentStep] = 1; // MST 채택
      totalWeight += w;
      selectedCount++;
      statusMsg = "Edge (" + u + " - " + v + ", weight " + w + ") -> ADDED to MST! (" + selectedCount + "/" + (numNodes - 1) + ")";
    } else {
      edgeState[currentStep] = 2; // 사이클 발생으로 제외
      statusMsg = "Edge (" + u + " - " + v + ", weight " + w + ") -> REJECTED (Cycle detected)";
    }
    
    currentStep++;
    
    if (selectedCount == numNodes - 1 || currentStep == numEdges) {
      isFinished = true;
      statusMsg = "MST Complete! Total Minimum Weight = " + totalWeight + "   (Press R to Reset)";
    }
  }
}

void draw() {
  background(248);
  
  // 1. 상단 상태 메시지
  if (isFinished) {
    fill(0, 130, 210);
  } else {
    fill(30);
  }
  textSize(18);
  text(statusMsg, width / 2, 35);
  
  // 2. 간선(Edge) 그리기
  for (int i = 0; i < numEdges; i++) {
    int u = edges[i][0];
    int v = edges[i][1];
    int w = edges[i][2];
    
    if (edgeState[i] == 1) {
      stroke(30, 180, 90);   // MST 선택된 간선: 굵은 초록색
      strokeWeight(5);
    } else if (edgeState[i] == 2) {
      stroke(230, 90, 90, 110); // 사이클 제외된 간선: 옅은 빨간색
      strokeWeight(2);
    } else if (i == currentStep && !isFinished) {
      stroke(255, 170, 0);   // 다음 검사 대상 간선: 주황색
      strokeWeight(4);
    } else {
      stroke(180);           // 미검사 간선: 회색
      strokeWeight(2);
    }
    
    line(nodeX[u], nodeY[u], nodeX[v], nodeY[v]);
    
    // 간선 중앙에 가중치 표시
    float midX = (nodeX[u] + nodeX[v]) / 2;
    float midY = (nodeY[u] + nodeY[v]) / 2;
    
    fill(255);
    noStroke();
    ellipse(midX, midY, 26, 26);
    
    if (edgeState[i] == 1) fill(20, 140, 60);
    else if (edgeState[i] == 2) fill(210, 70, 70);
    else fill(40);
    
    textSize(14);
    text(w, midX, midY);
  }
  
  // 3. 정점(Node) 그리기
  for (int i = 0; i < numNodes; i++) {
    fill(255);
    stroke(50);
    strokeWeight(2.5);
    ellipse(nodeX[i], nodeY[i], 44, 44);
    
    fill(20);
    textSize(17);
    text(i, nodeX[i], nodeY[i]);
  }
  
  // 4. 하단 정렬된 간선 리스트 표시 (진행 상황)
  float boxW = 68;
  float startX = (width - numEdges * boxW) / 2;
  float startY = 550;
  
  fill(70);
  textSize(13);
  text("Sorted Edges by Weight (Smallest to Largest):", width / 2, startY - 18);
  
  for (int i = 0; i < numEdges; i++) {
    float x = startX + i * boxW;
    if (edgeState[i] == 1) fill(120, 230, 150);
    else if (edgeState[i] == 2) fill(250, 170, 170);
    else if (i == currentStep && !isFinished) fill(255, 235, 160);
    else fill(235);
    
    stroke(150);
    strokeWeight(1);
    rect(x, startY, boxW - 4, 38, 4);
    
    fill(20);
    textSize(11);
    text("(" + edges[i][0] + "-" + edges[i][1] + ") : " + edges[i][2], x + (boxW - 4) / 2, startY + 19);
  }
}

void mousePressed() {
  nextStep();
}

void keyPressed() {
  if (key == ' ') {
    nextStep();
  } else if (key == 'r' || key == 'R') {
    initGraph();
  }
}
