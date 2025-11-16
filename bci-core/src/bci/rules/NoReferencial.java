package bci.rules;

import bci.user.User;
import bci.work.Work;

public class NoReferencial extends Rules{
    public NoReferencial() {}

    @Override
    public boolean check(User u, Work w){
        return!(w.getType().equals("Referencial"));
    }

    @Override
    public int getRuleId() {
        return 3;
    }
}
