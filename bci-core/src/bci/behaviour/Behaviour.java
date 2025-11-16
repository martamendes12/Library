package bci.behaviour;

import java.io.Serializable;

import bci.user.User;
import bci.work.Work;

public abstract class Behaviour implements Serializable {
    @java.io.Serial
    private static final long serialVersionUID = 20251007001L;

    public Behaviour(){}

    public abstract String getBehaviourName();

    public abstract int requestLoanDuration(User u, Work w);

}
