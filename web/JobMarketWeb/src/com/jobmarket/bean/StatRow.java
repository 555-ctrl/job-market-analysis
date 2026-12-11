package com.jobmarket.bean;

/** 统计结果JavaBean：标签+数值。 */
public class StatRow {

    private String label;
    private long count;
    private double avgSalary;

    public StatRow() {
    }

    public StatRow(String label, long count) {
        this.label = label;
        this.count = count;
    }

    public String getLabel() {
        return label;
    }

    public void setLabel(String label) {
        this.label = label;
    }

    public long getCount() {
        return count;
    }

    public void setCount(long count) {
        this.count = count;
    }

    public double getAvgSalary() {
        return avgSalary;
    }

    public void setAvgSalary(double avgSalary) {
        this.avgSalary = avgSalary;
    }
}
