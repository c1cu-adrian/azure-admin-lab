# Portal Steps

## 1. Confirm context
- Sign in to the lab tenant. Check the directory and subscription in the portal header.

## 2. Budget
1. Cost Management > Budgets > Add. Scope: the lab subscription.
2. Name `lab-monthly-budget`, reset period Monthly, amount `<your amount>`.
3. Alert conditions: 50, 80, 100 percent of budget (Actual), and 100 percent (Forecasted).
4. Alert recipients: `<alert-email>` addresses.

## 3. Policy
Policy > Authoring > Assignments > Assign policy. Scope: the subscription. Policy enforcement: Disabled (audit) at first.
1. **Allowed locations** - choose your lab regions.
2. **Allowed virtual machine size SKUs** - choose small B-series sizes.
3. **Require a tag on resource groups** - four assignments, tag names `Owner`, `Purpose`, `Lab`, `AutoDelete`.

After testing, edit each assignment and set enforcement to Enabled.

## 4. Activity log (optional)
- Create a small Log Analytics workspace in a never-deleted resource group; set retention to 30 days.
- Monitor > Activity log > Export Activity Logs > send to the workspace.

## 5. Auto-shutdown
- For each VM: Operations > Auto-shutdown > Enabled, time 23:00, time zone Eastern.

## 6. Test
- Try to create a resource group without tags. Try a VM in a disallowed region. Note what the portal says.
