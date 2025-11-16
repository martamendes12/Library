package bci.rules;

import bci.user.User;
import bci.work.Work;

public class Noavailablecopies extends Rules{
    public Noavailablecopies() {}

    @Override
    public boolean check(User u, Work w){
        return w.getAvailableCopies()>0;
    }
   
    @Override
    public int getRuleId() {
        return 4;
    }
}