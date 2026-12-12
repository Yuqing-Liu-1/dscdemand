# Computational Modeling Reflection

My research asks whether the COVID-19 surge in hand sanitizer purchases
created delayed demand for hand lotion. Purchase records alone cannot answer
this, because lotion is storable: a household that buys may be restocking,
not using more. `dscdemand` handles this with a dynamic model of weekly
household purchases. Looking at it through the course's Analytical, Physical,
and Data-Driven lens, I would call it about 40% data-driven, 35% analytical,
and 25% physical. The structure comes from economic theory, the dynamics are
simulated forward like a physical system, and every number I report comes
from fitting the model to data.

**Analytical.** The model is written down before any data are used. A
household compares the value of buying now with the value of waiting, and
that comparison is a Bellman equation. The two stocks follow fixed laws,
$K' = \eta K + S$ for exposure and $\xi' = \rho\xi + Q$ for inventory, and I
fix $\eta$, $\rho$, and the discount factor rather than estimate them. These
choices are assumptions, and the results depend on them. The analytical
module taught me the main way I check them. In the decay-model exercise, two
parameters traded off along a flat valley of equally good fits. My model has
the same problem between the intercept and the inventory effect. So I now
simulate data from known parameters first and test that the estimator gets
them back (`test_parameter_recovery`).

**Physical.** The physical modeling module described a model as states plus
rules for moving between them. My model has exactly that form: each household
sits at a point on a grid of exposure and inventory, and buying moves it to a
new point. The SIR discussion of compartment models versus agent-based models
also maps onto my code. `shock_response` moves the share of households in
each state forward week by week, like a compartment model. `simulate` draws
individual households, like an agent-based model. Discretizing the stocks has
the same cost as a finite-difference grid: it makes the problem solvable but
loses accuracy. I have not yet checked how much my results change with a finer
grid, and that is the first thing I would add.

**Data-driven.** The parameters that matter for my question, the spillover
from sanitizer and the inventory effect, can only come from data. I estimate
them by maximum likelihood with a dynamic logit. In the data-driven module I
considered AutoML, but it fits my goal poorly because I need coefficients I
can interpret, not the best prediction score. Unobserved differences between
households are the main threat: frequent buyers both buy more and hold more
inventory. The EM step estimates household types so that this is not mistaken
for a stockpiling effect. My evidence for trusting the fit is parameter
recovery on simulated data, the match between predicted and observed weekly
purchase rates, and BIC when I compare one-type and two-type models.

**Conclusion.** The three parts depend on each other. Without the analytical
structure the estimates have no economic meaning, and without the data the
structure is only a story. The forward simulation is what turns the estimates
into an answer about delayed demand. The biggest practical limit is that my
real data, the Nielsen panel, are restricted. I therefore made the synthetic
panel match the real schema, so anyone can rerun everything except the final
real-data estimation. The course also changed how I work. I now run my 36-hour
data processing as batch jobs on the HPCC and keep my code in sync with Git.
