# Using Grafana

Grafana has a marvelous datasource type called
[Infinity](https://grafana.com/grafana/plugins/yesoreyeram-infinity-datasource/). It is highly flexible in its own
right, and the numerous options it provides to configure additional functionality make it a great choice for
interacting with APIs for various purposes. In this case, it's used to access the OpenZiti management API to
retrieve reference information for transforming the zitiIds (Identity, Edge Router, etc.) to their human-readable
names.

## Prerequisites

- A Grafana instance
- The Infinity datasource for Grafana installed
- Sufficient access to the Grafana instance to allow the provisioning of datasources and creation of dashboards
- An OpenZiti admin user identity

### Configure the datasource

The configuration of the datasource is simple, but a little nonintuitive.

Set the name of the server, in this case your network controller, but no authentication. This seems odd for a secure
network, but the datasource does not provide (at this level) the tools needed to interact with the authentication
endpoint to receive an API Session token.

![Infinity datasource authentication configuration](/img/Infinity_noAuth.png)

In the network section, you can provide the CA certificate for the controller, or skip TLS verification, depending
on your security posture needs. To obtain the CA cert, use an identity.json file from the network instance and the
command `ziti ops unwrap <IDENTITY.JSON>`. This will break out the certificate, CA, and key file from the identity
individually, then just copy and paste the CA into the entry field provided when selecting **With CA Cert**.

![Infinity datasource network configuration](/img/Infinity_CACert.png)

## Create a dashboard

- Create a new dashboard, select the **Settings** gear in the upper right, and go to the **Variables** option.
- Add a variable.

  :::caution
  Use the authenticate endpoint and your credentials to retrieve the bearer token for use in the headers of the
  requests for actual data. Note that these are part of the configuration, and therefore you must be careful about
  editor and admin access to the Grafana instance and node to protect these credentials.
  :::

- Build the query as below, entering your edge management API socket address.

  ![Variable query configuration](/img/bearer_token_variable.png)

- Open the URL options by selecting the **Headers, Body, Request params** button to the right of the URL and
  configure as below, entering the username and password from your identity.

  ![Variable query URL options configuration](/img/bearer_token_variable_url_options.png)

- In the **Parsing options** and **Result fields**, enter the below. The Infinity datasource provides JSONPath
  functionality, which is used here to extract the API Session token for use in the panel queries.

  ![Variable parsing options configuration](/img/bearer_token_variable_parsing.png)

- Click **Save dashboard**.

  :::caution
  Once you have verified the query is working properly, you should hide the variable and label on the dashboard, as
  it is a *live* token for the identity used to access the API. Again, be very mindful of the access users have to
  the Grafana instance and node for security reasons.
  :::

- Add a new visualization to the dashboard, and configure the query as below.

  ![Identities API Query configuration](/img/api_identities_query.png)

- Select the **Headers, Request params** button next to the URL field.
- Enter the `zt-session` header as below.

  ![Query header configuration](/img/query_header_config.png)

- Save and refresh. You have now read the management API and displayed the identity status information from your
  OpenZiti network.

  ![OpenZiti identity status](/img/identity_table.png)
