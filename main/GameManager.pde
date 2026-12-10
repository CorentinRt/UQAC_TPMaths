class GameManager
{
  GameState state = GameState.WAITING;
  
  // Score & timer
  ScoreManager scoreManager = new ScoreManager();
  GameTimer gameTimer = new GameTimer(40); // secondes par partie

  // Texts
  TextDisplay scoreDisplay;
  TextDisplay timerDisplay;
  
  TextDisplay waitingDisplayClickToPlay;
  TextDisplay gameOverDisplayScore;
  TextDisplay gameOverClickToRestart;
  
  TextDisplay menuDisplayNames;
  TextDisplay menuGameName;

  //Win
  boolean hasWon = false;
  
  GameManager(PFont font)
  {
    // Init texts
    scoreDisplay = new TextDisplay("Score : 0", 5, 30, font);
    scoreDisplay.SetBackground(color(0, 0, 0, 155), true);
    scoreDisplay.SetSize(30);
     
    timerDisplay = new TextDisplay("", width / 2, 42, font);
    timerDisplay.SetAlignment(CENTER);
    timerDisplay.SetSize(45);
   
    timerDisplay.SetBackground(color(0, 0, 0, 155), true);
    
    waitingDisplayClickToPlay = new TextDisplay("Appuyez sur clic gauche pour commencer", width / 2, height / 2, font);
    waitingDisplayClickToPlay.SetAlignment(CENTER);
    waitingDisplayClickToPlay.SetSize(25);
    
    gameOverDisplayScore = new TextDisplay("", width / 2, height / 2, font);
    gameOverDisplayScore.SetAlignment(CENTER);
    gameOverDisplayScore.SetSize(25);
    
    gameOverClickToRestart = new TextDisplay("Appuyez sur clic gauche pour retenter votre chance", width / 2, height / 2 + 40, font);
    gameOverClickToRestart.SetAlignment(CENTER);
    gameOverClickToRestart.SetSize(25);
    
    menuDisplayNames = new TextDisplay("Un jeu créé par Volodia Bussereau, Jérémy Lombard, Corentin Remot & Manon Wimmer", width / 2, height - 100, font);
    menuDisplayNames.SetAlignment(CENTER);
    menuDisplayNames.SetSize(20);
    
    menuGameName = new TextDisplay("Maths TP - Phase 1", width / 2, height / 2 -50, font);
    menuGameName.SetAlignment(CENTER);
    menuGameName.SetSize(80);
  }
  
  void StartGame()
  {
    state = GameState.PLAYING;
    hasWon = false; //Garder les textes
    scoreManager.Reset();
    gameTimer.Start();

    /*for (RigidBody rb : inGameRigidBodies){
      if (rb.isPersistent)
        continue;
        
        rb.DestroyParticle();
    }
    inGameRigidBodies.clear();*/
    for (Particle p : inGameProjectiles){
        p.DestroyParticle();
    }
    inGameProjectiles.clear();

    // Music
    musicSound.loop();

    // Chamboule tout
    ArrayList<Vector3D> chambouleToutPos = new ArrayList<Vector3D>();
    chambouleToutPos.add(new Vector3D(-20, 10, -40));
    chambouleToutPos.add(new Vector3D(0, 10, -40));
    chambouleToutPos.add(new Vector3D(20, 10, -40));

    chambouleToutPos.add(new Vector3D(-10, -10, -40));
    chambouleToutPos.add(new Vector3D(10, -10, -40));

    chambouleToutPos.add(new Vector3D(0, -30, -40));

    chambouleToutManager.SetupChambouleTout
    (
      100, 
      chambouleToutPos, 
      INFINITE_MASS, 
      10,
      5,
      5,
      5
    );
  }
  
  void EndGame()
  {
    state = GameState.GAME_OVER;
    hasWon = false; //Garder les textes
    gameTimer.Stop();
    
    gameOverDisplayScore.SetText("Partie terminée ! Score final : " + scoreManager.GetScore());

    // Music
    musicSound.stop();

    // Chamboule tout
    chambouleToutManager.ResetChambouleTout();
  }

  void WinGame()
  {
    hasWon = true;
    state = GameState.GAME_OVER;

    int timeBonus = ceil(gameTimer.GetRemainingTime()) * 10;
    scoreManager.AddScore(timeBonus);
    gameTimer.Stop();

    gameOverDisplayScore.SetText("Niveau terminé ! Score final : " + scoreManager.GetScore());

    // Music
    musicSound.stop();
  }

  boolean CheckEndCondition()
  {
    return gameTimer.IsFinished();
  }
  
   void Update(float deltaTime)
  {
    // Update texts draws
    UpdateTexts(deltaTime);
    
    if (state != GameState.PLAYING) 
      return;
      
    // --- Game playing updates --- //

    // Update texts values
    timerDisplay.SetText("Temps : " + nf(gameTimer.GetRemainingTime(), 0, 1) + "s");
    scoreDisplay.SetText("Score : " + scoreManager.GetScore());
    
    gameTimer.Update(deltaTime);
    
    if (CheckEndCondition())
    {
      EndGame();
    }
    // --- Game playing updates --- //
  }
  
  void UpdateTexts(float deltaTime)
  {
    switch (state)
    {
      // Waiting = waiting display
      case WAITING:
        DrawFullscreenOverlay(color(0, 0, 0, 255));
        waitingDisplayClickToPlay.Update(deltaTime);
        menuDisplayNames.Update(deltaTime);
        menuGameName.Update(deltaTime);
        break;
        
      // Play = score + timer
      case PLAYING:
        scoreDisplay.Update(deltaTime);
        timerDisplay.Update(deltaTime);
        break;
        
      // Game over = game over display
      case GAME_OVER:
        DrawFullscreenOverlay(color(0, 0, 0, 255));
        gameOverDisplayScore.Update(deltaTime);
        menuDisplayNames.Update(deltaTime);
        menuGameName.Update(deltaTime);
        gameOverClickToRestart.Update(deltaTime);
        break;
    }
  }
  
  void DrawFullscreenOverlay(color c)
  {
    pushStyle();
    noStroke();
    fill(c);
    rect(0, 0, width, height);
    popStyle();
  }
  
  void AddScore(int amount)
  {
    scoreManager.AddScore(amount);
  }
}
