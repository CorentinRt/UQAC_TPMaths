class UpdateManager
{
  ArrayList<IUpdatable> updatables = new ArrayList<IUpdatable>();

  void Register(IUpdatable obj)
  {
    updatables.add(obj);
  }

  void Unregister(IUpdatable obj)
  {
    updatables.remove(obj);
  }

  void UpdateAll(float deltaTime)
  {
    for (int i = 0; i < updatables.size(); ++i){

      IUpdatable updatable = updatables.get(i);

      if (updatable == null)
        continue;

      updatable.Update(deltaTime);
    }
  }
}
