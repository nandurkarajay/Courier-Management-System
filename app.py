from flask import Flask, render_template, request,redirect, url_for, flash
from db import get_connection

app = Flask(__name__)

app.secret_key = "change-this-secret-key"


@app.route("/")
def index():

    # Get selected status from dropdown
    selected_status = request.args.get("status", "All Status")

    conn = get_connection()
    cursor = conn.cursor(dictionary=True)

    # SQL query
    query = """
        SELECT
            c.courier_id,
            cu.cname AS Customer_Name,
            c.receiver_name AS Receiver_Name,
            c.status AS Status,
            c.pay_amt AS Amount_Paid,
            m.mname AS Mode,
            c.delivery_date,
            cu.cadd AS Initial_Address,
            b.address AS Destination_Address
        FROM Courier c
        JOIN Customer cu ON cu.cid = c.cid
        JOIN Branch b ON b.bid = c.d_bid
        JOIN Mode m ON m.mid = c.mode_id
    """

    # Apply status filter
    if selected_status != "All Status":
        query += " WHERE c.status = %s"
        cursor.execute(query + " ORDER BY c.delivery_date DESC LIMIT 5",
                       (selected_status,))
    else:
        cursor.execute(query + " ORDER BY c.delivery_date DESC LIMIT 5")

    courier = cursor.fetchall()

    cursor.close()
    conn.close()

    return render_template(
        "index.html",
        courier=courier,
        selected_status=selected_status
    )


if __name__ == "__main__":
    app.run(debug=True)
