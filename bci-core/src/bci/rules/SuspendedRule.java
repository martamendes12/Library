package bci.rules;

import bci.user.User;
import bci.work.Work;

public class SuspendedRule extends Rules{
    public SuspendedRule() {}

    @Override
    public boolean check(User u, Work w){
        String status = u.getStatus().getStatus();
        return !(status.equals("SUSPENDED"));
    }

    @Override
    public int getRuleId() {
        return 2;
    }
}