1. On the left side nav bar, click **Ziti Policies**.
2. On the top nav bar, click **Service Edge Router Policies**.
3. In the top right corner of the screen, click the **plus** icon to add a new Service Edge Router Policy.
4. Choose a name for the Service Edge Router Policy, such as `My Service Edge Router Policy`.
5. Enter the services you want to include in the policy.
    1. Specific services can be referenced by ID or name using `@`. For example, a service called `ssh` can be
       referenced using `@ssh`.
    2. Services can be referenced by role attribute using `#`. For example, any service that has the `sales` role
       attribute will be included if `#sales` is included in the service roles list.
6. Enter the edge routers you want to include in the policy.
    1. Specific edge routers can be referenced by ID or name using `@`. For example, an edge router called
       `us-east-4` can be referenced using `@us-east-4`.
    2. Edge routers can be referenced by role attribute using `#`. For example, any edge router that has the
       `us-east` role attribute will be included if `#us-east` is included in the edge routers roles list.
7. Specify the role semantic.
    1. If you select `Has Any Role` then if you specify multiple roles then all entities which include **any** of
       the roles will be included.
    2. If you select `Must Have All Roles`, then if you specify multiple roles then only entities which include
       **all** of the given roles will be included.
8. Click **Save**.
