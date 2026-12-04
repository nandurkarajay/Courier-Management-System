

import os
import secrets
from datetime import datetime
from decimal import Decimal, InvalidOperation

from flask import Flask, make_response, render_template, request, redirect, url_for, flash
from mysql.connector import Error as MySQLError
from database.db_connection import get_connection

app = Flask(__name__)

app.secret_key = os.getenv("FLASK_SECRET_KEY") or secrets.token_hex(32)


@app.route("/")
@app.route("/dashboard")
def dashboard():
    search_name = request.args.get("name", "").strip()
    status_filter = request.args.get("status", "").strip()
    status_options = [
        "Booked",
        "In Transit",
        "Delivered",
        "Cancelled",
        "Returned",
    ]

    if status_filter and status_filter not in status_options:
        return "Invalid courier status filter.", 400

    conn = get_connection()

    if conn is None:
        return "Database connection failed.", 503

    cursor = None

    query = """
    SELECT
        COUNT(*),
        SUM(status = 'In Transit'),
        SUM(status = 'Delivered'),
        COALESCE(SUM(pay_amt), 0)
    FROM Courier
    """

    recent_query = """
        SELECT
            c.courier_id,
            cu.cname,
            sb.name,
            db.name,
            m.mname,
            c.receiver_name,
            c.pay_amt,
            c.status
        FROM Courier c
        JOIN Customer cu
            ON c.cid = cu.cid
        JOIN Branch sb
            ON c.s_bid = sb.bid
        JOIN Branch db
            ON c.d_bid = db.bid
        JOIN Mode m
            ON c.mode_id = m.mid
    """
    query_filters = []
    query_params = []

    if search_name:
        query_filters.append(
            "(cu.cname LIKE %s OR c.receiver_name LIKE %s)"
        )
        name_pattern = f"%{search_name}%"
        query_params.extend([name_pattern, name_pattern])

    if status_filter:
        query_filters.append("c.status = %s")
        query_params.append(status_filter)

    if query_filters:
        recent_query += " WHERE " + " AND ".join(query_filters)

    recent_query += " ORDER BY c.courier_id DESC"
    if not query_filters:
        recent_query += " LIMIT 5"

    try:
        cursor = conn.cursor()
        cursor.execute(query)
        result = cursor.fetchone()
        cursor.execute(recent_query, tuple(query_params))
        recent_bookings = cursor.fetchall()

    except Exception as e:
        print("Dashboard READ Error:", e)
        return "Unable to load dashboard.", 500

    finally:
        if cursor:
            cursor.close()

        conn.close()

    total_couriers = result[0]
    in_transit = result[1] or 0
    delivered = result[2] or 0
    total_revenue = result[3]

    return render_template(
        'dashboard.html',
        total_couriers=total_couriers,
        in_transit=in_transit,
        delivered=delivered,
        total_revenue=total_revenue,
        recent_bookings=recent_bookings,
        search_name=search_name,
        status_filter=status_filter,
        status_options=status_options,
        filtered_bookings=bool(query_filters)
    )


@app.route("/analytics")
def business_analytics():
    conn = get_connection()

    if conn is None:
        return "Database connection failed.", 503

    cursor = None

    try:
        cursor = conn.cursor(dictionary=True)
        cursor.execute("""
            SELECT DISTINCT
                DATE_FORMAT(`date`, '%Y-%m') AS month_key,
                DATE_FORMAT(`date`, '%M %Y') AS month_label
            FROM Courier
            WHERE `date` IS NOT NULL
            ORDER BY month_key DESC
        """)
        available_months = cursor.fetchall()

        selected_month = request.args.get("month", "All").strip()
        valid_months = {month["month_key"] for month in available_months}

        if selected_month != "All" and selected_month not in valid_months:
            return "Invalid analytics month filter.", 400

        date_filter = ""
        params = ()
        if selected_month != "All":
            month_start = datetime.strptime(selected_month, "%Y-%m").date().replace(day=1)
            date_filter = """
                WHERE c.`date` >= %s
                AND c.`date` < DATE_ADD(%s, INTERVAL 1 MONTH)
            """
            params = (month_start, month_start)

        def fetch_one(query):
            cursor.execute(query, params)
            return cursor.fetchone()

        def fetch_all(query):
            cursor.execute(query, params)
            return cursor.fetchall()

        top_customers = fetch_all(f"""
            SELECT
                cu.cname AS customer_name,
                COUNT(c.courier_id) AS total_bookings,
                COALESCE(SUM(c.pay_amt), 0) AS total_spent
            FROM Courier c
            JOIN Customer cu ON c.cid = cu.cid
            {date_filter}
            GROUP BY cu.cid, cu.cname
            ORDER BY total_spent DESC, total_bookings DESC
            LIMIT 10
        """)

        most_used_mode = fetch_one(f"""
            SELECT
                m.mname AS mode_name,
                COUNT(c.courier_id) AS total_bookings
            FROM Courier c
            JOIN Mode m ON c.mode_id = m.mid
            {date_filter}
            GROUP BY m.mid, m.mname
            ORDER BY total_bookings DESC
            LIMIT 1
        """)

        mode_bookings = fetch_all(f"""
            SELECT
                m.mname AS mode_name,
                COUNT(c.courier_id) AS total_bookings,
                COALESCE(SUM(c.pay_amt), 0) AS total_revenue
            FROM Courier c
            JOIN Mode m ON c.mode_id = m.mid
            {date_filter}
            GROUP BY m.mid, m.mname
            ORDER BY total_bookings DESC
        """)

        highest_revenue_mode = fetch_one(f"""
            SELECT
                m.mname AS mode_name,
                COALESCE(SUM(c.pay_amt), 0) AS total_revenue
            FROM Courier c
            JOIN Mode m ON c.mode_id = m.mid
            {date_filter}
            GROUP BY m.mid, m.mname
            ORDER BY total_revenue DESC
            LIMIT 1
        """)

        revenue_summary = fetch_one(f"""
            SELECT
                COUNT(c.courier_id) AS total_bookings,
                COALESCE(SUM(c.pay_amt), 0) AS total_revenue,
                COALESCE(AVG(c.pay_amt), 0) AS average_amount
            FROM Courier c
            {date_filter}
        """)

        highest_booking = fetch_one(f"""
            SELECT
                c.courier_id,
                cu.cname AS customer_name,
                c.receiver_name,
                c.pay_amt AS amount_paid,
                m.mname AS mode_name
            FROM Courier c
            JOIN Customer cu ON c.cid = cu.cid
            JOIN Mode m ON c.mode_id = m.mid
            {date_filter}
            ORDER BY c.pay_amt DESC, c.courier_id DESC
            LIMIT 1
        """)

        status_summary = fetch_all(f"""
            SELECT
                c.status,
                COUNT(c.courier_id) AS total_bookings
            FROM Courier c
            {date_filter}
            GROUP BY c.status
            ORDER BY total_bookings DESC
        """)

        total_bookings = revenue_summary["total_bookings"] or 0
        delivered_count = sum(
            row["total_bookings"]
            for row in status_summary
            if row["status"] and row["status"].strip().lower() == "delivered"
        )
        delivery_success_rate = (
            round(delivered_count / total_bookings * 100, 1)
            if total_bookings
            else 0
        )

    except MySQLError as e:
        print("Business analytics READ Error:", e)
        return "Unable to load business analytics.", 500

    finally:
        if cursor:
            cursor.close()
        conn.close()

    return render_template(
        "analytics.html",
        available_months=available_months,
        selected_month=selected_month,
        top_customers=top_customers,
        most_used_mode=most_used_mode,
        mode_bookings=mode_bookings,
        highest_revenue_mode=highest_revenue_mode,
        revenue_summary=revenue_summary,
        highest_booking=highest_booking,
        status_summary=status_summary,
        delivery_success_rate=delivery_success_rate,
    )


@app.route("/edit")
def edit_hub():
    return render_template("edit_hub.html")


@app.route("/customers")
def customers():

    conn = get_connection()

    if conn is None:
        return "Database connection failed.", 503

    cursor = None

    try:
        cursor = conn.cursor(dictionary=True)

        query = """
        SELECT *
        FROM Customer
        ORDER BY cid DESC
        """

        cursor.execute(query)

        customer_data = cursor.fetchall()

        return render_template(
            "customers.html",
            customers=customer_data
        )

    except Exception as e:
        print("Customer READ Error:", e)
        return "Unable to fetch customer records.", 500

    finally:
        if cursor:
            cursor.close()

        conn.close()


@app.route("/add-customer", methods=["GET", "POST"])
def add_customer():

    # Display form when employee opens the page
    if request.method == "GET":
        return render_template("add_customer.html")

    # Receive submitted form data
    cname = request.form.get("cname", "").strip()
    ph = request.form.get("ph", "").strip()
    cadd = request.form.get("cadd", "").strip()
    email = request.form.get("email", "").strip()
    city_id = request.form.get("city_id", "").strip()

    # Basic server-side validation
    if not all([cname, ph, cadd, email, city_id]):
        flash("All fields are required.", "danger")
        return redirect(url_for("add_customer"))

    try:
        city_id = int(city_id)
    except ValueError:
        flash("Please enter a valid City ID.", "danger")
        return redirect(url_for("add_customer"))

    conn = get_connection()

    if conn is None:
        flash("Database connection failed.", "danger")
        return redirect(url_for("add_customer"))

    cursor = None

    try:
        cursor = conn.cursor()

        query = """
        INSERT INTO Customer
        (cname, ph, cadd, email, city_id)
        VALUES (%s, %s, %s, %s, %s)
        """

        values = (cname, ph, cadd, email, city_id)

        cursor.execute(query, values)

        conn.commit()

        flash("Customer added successfully!", "success")

    except Exception as e:
        conn.rollback()
        flash(f"Unable to add customer: {e}", "danger")

    finally:
        if cursor:
            cursor.close()

        conn.close()

    return redirect(url_for("customers"))

@app.route("/edit-customer/<int:cid>", methods=["GET", "POST"])
def edit_customer(cid):

    conn = get_connection()

    if conn is None:
        flash("Database connection failed.", "danger")
        return redirect(url_for("customers"))

    cursor = None

    try:
        cursor = conn.cursor(dictionary=True)

        # GET: Fetch existing customer details
        if request.method == "GET":

            query = """
            SELECT *
            FROM Customer
            WHERE cid = %s
            """

            cursor.execute(query, (cid,))
            customer = cursor.fetchone()

            if customer is None:
                flash("Customer not found.", "danger")
                return redirect(url_for("customers"))

            return render_template(
                "edit_customer.html",
                customer=customer
            )

        # POST: Receive updated form data
        cname = request.form.get("cname", "").strip()
        ph = request.form.get("ph", "").strip()
        cadd = request.form.get("cadd", "").strip()
        email = request.form.get("email", "").strip()
        city_id = request.form.get("city_id", "").strip()

        if not all([cname, ph, cadd, email, city_id]):
            flash("All fields are required.", "danger")
            return redirect(url_for("edit_customer", cid=cid))

        try:
            city_id = int(city_id)
        except ValueError:
            flash("Please enter a valid City ID.", "danger")
            return redirect(url_for("edit_customer", cid=cid))

        # Execute UPDATE query
        query = """
        UPDATE Customer
        SET cname = %s,
            ph = %s,
            cadd = %s,
            email = %s,
            city_id = %s
        WHERE cid = %s
        """

        values = (cname, ph, cadd, email, city_id, cid)

        cursor.execute(query, values)

        conn.commit()

        flash("Customer updated successfully!", "success")

        return redirect(url_for("customers"))

    except Exception as e:
        conn.rollback()
        print("Customer UPDATE Error:", e)
        flash("Unable to update customer.", "danger")
        return redirect(url_for("customers"))

    finally:
        if cursor:
            cursor.close()

        conn.close()

@app.route("/delete-customer/<int:cid>", methods=["POST"])
def delete_customer(cid):

    conn = get_connection()

    if conn is None:
        flash("Database connection failed.", "danger")
        return redirect(url_for("customers"))

    cursor = None

    try:
        cursor = conn.cursor()

        query = """
        DELETE FROM Customer
        WHERE cid = %s
        """

        cursor.execute(query, (cid,))

        if cursor.rowcount == 0:
            flash("Customer not found.", "warning")
        else:
            conn.commit()
            flash("Customer deleted successfully!", "success")

    except Exception as e:
        conn.rollback()
        print("Customer DELETE Error:", e)
        flash(
            "Cannot delete customer. Existing courier bookings may be linked to this customer.",
            "danger"
        )

    finally:
        if cursor:
            cursor.close()

        conn.close()

    return redirect(url_for("customers"))

@app.route("/cities")
def cities():

    conn = get_connection()

    if conn is None:
        return "Database connection failed.", 503

    cursor = None

    try:
        cursor = conn.cursor(dictionary=True)

        query = """
        SELECT * FROM City
        ORDER BY city_id DESC
        """

        cursor.execute(query)

        city_data = cursor.fetchall()

        return render_template(
            "cities.html",
            cities=city_data
        )

    except Exception as e:
        print("City READ Error:", e)
        return "Unable to fetch city records.", 500

    finally:
        if cursor:
            cursor.close()

        conn.close()

@app.route("/add-city", methods=["GET", "POST"])
def add_city():

    if request.method == "GET":
        return render_template("add_city.html")

    cname = request.form.get("cname", "").strip()

    if not cname:
        flash("City name is required.", "danger")
        return redirect(url_for("add_city"))

    conn = get_connection()

    if conn is None:
        flash("Database connection failed.", "danger")
        return redirect(url_for("add_city"))

    cursor = None

    try:
        cursor = conn.cursor()

        query = """
        INSERT INTO City (cname)
        VALUES (%s)
        """

        cursor.execute(query, (cname,))

        conn.commit()

        flash("City added successfully!", "success")

    except Exception as e:
        conn.rollback()
        print("City INSERT Error:", e)
        flash("Unable to add city. It may already exist.", "danger")

    finally:
        if cursor:
            cursor.close()

        conn.close()

    return redirect(url_for("cities"))

@app.route("/edit-city/<int:city_id>", methods=["GET", "POST"])
def edit_city(city_id):

    conn = get_connection()

    if conn is None:
        flash("Database connection failed.", "danger")
        return redirect(url_for("cities"))

    cursor = None

    try:
        cursor = conn.cursor(dictionary=True)

        # GET: Fetch existing city details
        if request.method == "GET":

            query = """
            SELECT *
            FROM City
            WHERE city_id = %s
            """

            cursor.execute(query, (city_id,))
            city = cursor.fetchone()

            if city is None:
                flash("City not found.", "danger")
                return redirect(url_for("cities"))

            return render_template(
                "edit_city.html",
                city=city
            )

        # POST: Receive updated city name
        cname = request.form.get("cname", "").strip()

        if not cname:
            flash("City name is required.", "danger")
            return redirect(url_for("edit_city", city_id=city_id))

        # Execute UPDATE query
        query = """
        UPDATE City
        SET cname = %s
        WHERE city_id = %s
        """

        values = (cname, city_id)

        cursor.execute(query, values)

        conn.commit()

        flash("City updated successfully!", "success")

        return redirect(url_for("cities"))

    except Exception as e:
        conn.rollback()
        print("City UPDATE Error:", e)
        flash("Unable to update city. The city name may already exist.", "danger")
        return redirect(url_for("cities"))

    finally:
        if cursor:
            cursor.close()

        conn.close()
@app.route("/delete-city/<int:city_id>", methods=["POST"])
def delete_city(city_id):

    conn = get_connection()

    if conn is None:
        flash("Database connection failed.", "danger")
        return redirect(url_for("cities"))

    cursor = None

    try:
        cursor = conn.cursor()

        query = """
        DELETE FROM City
        WHERE city_id = %s
        """

        cursor.execute(query, (city_id,))

        if cursor.rowcount == 0:
            flash("City not found.", "warning")

        else:
            conn.commit()
            flash("City deleted successfully!", "success")

    except Exception as e:
        conn.rollback()

        print("City DELETE Error:", e)

        flash(
            "Cannot delete this city because customers or branches may be linked to it.",
            "danger"
        )

    finally:
        if cursor:
            cursor.close()

        conn.close()

    return redirect(url_for("cities"))

@app.route("/branches")
def branches():

    conn = get_connection()

    if conn is None:
        return "Database connection failed.", 503

    cursor = None

    try:
        cursor = conn.cursor(dictionary=True)

        query = """
        SELECT
            b.bid,
            b.name,
            b.address,
            b.pin,
            b.cityid,
            c.cname
        FROM Branch b
        LEFT JOIN City c
            ON b.cityid = c.city_id
        ORDER BY b.bid DESC
        """

        cursor.execute(query)

        branch_data = cursor.fetchall()

        return render_template(
            "branches.html",
            branches=branch_data
        )

    except Exception as e:
        print("Branch READ Error:", e)
        return "Unable to fetch branch records.", 500

    finally:
        if cursor:
            cursor.close()

        conn.close()
@app.route("/add-branch", methods=["GET", "POST"])
def add_branch():

    conn = get_connection()

    if conn is None:
        return "Database connection failed.", 503

    cursor = None

    try:
        cursor = conn.cursor(dictionary=True)

        # Fetch cities for dropdown
        cursor.execute("""
            SELECT city_id, cname
            FROM City
            ORDER BY cname
        """)

        cities = cursor.fetchall()

        # GET: Display branch form
        if request.method == "GET":

            return render_template(
                "add_branch.html",
                cities=cities
            )

        # POST: Receive form data
        name = request.form.get("name", "").strip()
        address = request.form.get("address", "").strip()
        cityid = request.form.get("cityid", "").strip()
        pin = request.form.get("pin", "").strip()

        if not all([name, address, cityid, pin]):
            flash("All fields are required.", "danger")

            return render_template(
                "add_branch.html",
                cities=cities
            )

        try:
            cityid = int(cityid)

        except ValueError:
            flash("Please select a valid city.", "danger")

            return render_template(
                "add_branch.html",
                cities=cities
            )

        # INSERT query
        query = """
            INSERT INTO Branch
            (name, address, cityid, pin)
            VALUES (%s, %s, %s, %s)
        """

        values = (name, address, cityid, pin)

        cursor.execute(query, values)

        conn.commit()

        flash("Branch added successfully!", "success")

        return redirect(url_for("branches"))

    except Exception as e:

        conn.rollback()

        print("Branch INSERT Error:", e)

        flash("Unable to add branch. Please check the entered details.", "danger")

        return redirect(url_for("add_branch"))

    finally:

        if cursor:
            cursor.close()

        conn.close()


@app.route("/edit-branch/<int:bid>", methods=["GET", "POST"])
def edit_branch(bid):

    conn = get_connection()

    if conn is None:
        flash("Database connection failed.", "danger")
        return redirect(url_for("branches"))

    cursor = None

    try:
        cursor = conn.cursor(dictionary=True)

        cursor.execute("""
            SELECT city_id, cname
            FROM City
            ORDER BY cname
        """)
        cities = cursor.fetchall()

        if request.method == "GET":
            cursor.execute("""
                SELECT bid, name, address, cityid, pin
                FROM Branch
                WHERE bid = %s
            """, (bid,))
            branch = cursor.fetchone()

            if branch is None:
                flash("Branch not found.", "danger")
                return redirect(url_for("branches"))

            return render_template(
                "edit_branch.html",
                branch=branch,
                cities=cities
            )

        name = request.form.get("name", "").strip()
        address = request.form.get("address", "").strip()
        cityid = request.form.get("cityid", "").strip()
        pin = request.form.get("pin", "").strip()

        if not all([name, address, cityid, pin]):
            flash("All fields are required.", "danger")
            return redirect(url_for("edit_branch", bid=bid))

        try:
            cityid = int(cityid)
        except ValueError:
            flash("Please select a valid city.", "danger")
            return redirect(url_for("edit_branch", bid=bid))

        cursor.execute("SELECT bid FROM Branch WHERE bid = %s", (bid,))
        if cursor.fetchone() is None:
            flash("Branch not found.", "danger")
            return redirect(url_for("branches"))

        cursor.execute("""
            UPDATE Branch
            SET name = %s,
                address = %s,
                cityid = %s,
                pin = %s
            WHERE bid = %s
        """, (name, address, cityid, pin, bid))

        conn.commit()
        flash("Branch updated successfully!", "success")
        return redirect(url_for("branches"))

    except Exception as e:
        conn.rollback()
        print("Branch UPDATE Error:", e)
        flash("Unable to update branch. Please check the entered details.", "danger")
        return redirect(url_for("edit_branch", bid=bid))

    finally:
        if cursor:
            cursor.close()

        conn.close()

@app.route("/delete-branch/<int:bid>", methods=["POST"])
def delete_branch(bid):

    conn = get_connection()

    if conn is None:
        flash("Database connection failed.", "danger")
        return redirect(url_for("branches"))

    cursor = None

    try:
        cursor = conn.cursor()
        cursor.execute("DELETE FROM Branch WHERE bid = %s", (bid,))

        if cursor.rowcount == 0:
            flash("Branch not found.", "warning")
        else:
            conn.commit()
            flash("Branch deleted successfully!", "success")

    except Exception as e:
        conn.rollback()
        print("Branch DELETE Error:", e)
        flash(
            "Cannot delete this branch because courier bookings may be linked to it.",
            "danger"
        )

    finally:
        if cursor:
            cursor.close()

        conn.close()

    return redirect(url_for("branches"))
@app.route("/book-courier", methods=["GET", "POST"])
def book_courier():

    conn = get_connection()
    if conn is None:
        return "Database connection failed.", 503

    cursor = None

    try:
        cursor = conn.cursor()

        if request.method == "POST":
            cid = request.form.get("cid", "").strip()
            s_bid = request.form.get("s_bid", "").strip()
            d_bid = request.form.get("d_bid", "").strip()
            pay_amt = request.form.get("pay_amt", "").strip()
            mode_id = request.form.get("mode_id", "").strip()
            receiver_name = request.form.get("receiver_name", "").strip()
            receiver_ph = request.form.get("receiver_ph", "").strip()

            if not all([cid, s_bid, d_bid, pay_amt, mode_id, receiver_name, receiver_ph]):
                flash("All fields are required.", "danger")
                return redirect(url_for("book_courier"))

            try:
                cid = int(cid)
                s_bid = int(s_bid)
                d_bid = int(d_bid)
                mode_id = int(mode_id)
                pay_amt = Decimal(pay_amt)
            except (ValueError, InvalidOperation):
                flash("Please select valid options and enter a valid payment amount.", "danger")
                return redirect(url_for("book_courier"))

            if min(cid, s_bid, d_bid, mode_id) <= 0:
                flash("Please select valid customer, branch, and shipping mode options.", "danger")
                return redirect(url_for("book_courier"))

            if s_bid == d_bid:
                flash("Source and destination branches must be different.", "danger")
                return redirect(url_for("book_courier"))

            if (
                not pay_amt.is_finite()
                or pay_amt <= 0
                or pay_amt > Decimal("99999999.99")
                or pay_amt != pay_amt.quantize(Decimal("0.01"))
            ):
                flash("Payment must be between 0.01 and 99999999.99 with at most two decimal places.", "danger")
                return redirect(url_for("book_courier"))

            if len(receiver_name) > 150 or len(receiver_ph) > 15:
                flash("Receiver name or phone number exceeds the allowed length.", "danger")
                return redirect(url_for("book_courier"))

            query = """
            INSERT INTO Courier
            (cid, s_bid, d_bid, pay_amt, mode_id,
             `date`, receiver_name, receiver_ph,
             status, delivery_date)
            VALUES
            (%s, %s, %s, %s, %s,
             CURDATE(), %s, %s, 'Booked',
             DATE_ADD(CURDATE(), INTERVAL 7 DAY))
            """

            cursor.execute(query, (
                cid, s_bid, d_bid, pay_amt, mode_id,
                receiver_name, receiver_ph
            ))
            conn.commit()
            flash("Courier booked successfully!", "success")
            return redirect(url_for("book_courier"))

        cursor.execute("SELECT cid, cname FROM Customer ORDER BY cid DESC")
        customers = cursor.fetchall()

        cursor.execute("SELECT bid, name FROM Branch")
        branches = cursor.fetchall()

        cursor.execute("SELECT mid, mname FROM Mode")
        modes = cursor.fetchall()

        response = make_response(render_template(
            "book_courier.html",
            customers=customers,
            branches=branches,
            modes=modes
        ))
        response.headers["Cache-Control"] = "no-store"
        return response

    except Exception as e:
        if request.method == "POST":
            conn.rollback()
            print("Courier BOOKING Error:", e)
            flash(
                "Unable to book courier. Check the selected customer, branches, shipping mode, and payment details.",
                "danger"
            )
            return redirect(url_for("book_courier"))

        print("Courier booking form READ Error:", e)
        return "Unable to load courier booking form.", 500

    finally:
        if cursor:
            cursor.close()

        conn.close()
@app.route('/courier-records')
def courier_records():

    conn = get_connection()

    if conn is None:
        return "Database connection failed.", 503

    cursor = None

    query = """
    SELECT
        c.courier_id,
        cu.cname,
        sb.name AS source_branch,
        db.name AS destination_branch,
        m.mname,
        c.pay_amt,
        c.`date`,
        c.delivery_date,
        c.receiver_name,
        c.receiver_ph,
        c.status

    FROM Courier c

    JOIN Customer cu
        ON c.cid = cu.cid

    JOIN Branch sb
        ON c.s_bid = sb.bid

    JOIN Branch db
        ON c.d_bid = db.bid

    JOIN Mode m
        ON c.mode_id = m.mid

    ORDER BY c.courier_id DESC
    """

    try:
        cursor = conn.cursor()
        cursor.execute(query)
        couriers = cursor.fetchall()

    except Exception as e:
        print("Courier RECORDS Error:", e)
        return "Unable to fetch courier records.", 500

    finally:
        if cursor:
            cursor.close()

        conn.close()

    return render_template('courier_records.html', couriers=couriers)
@app.route('/update-courier/<int:courier_id>', methods=['GET', 'POST'])
def update_courier(courier_id):

    if request.method == 'POST':
        new_status = request.form.get('status', '').strip()
        allowed_statuses = {'Booked', 'In Transit', 'Delivered'}

        if new_status not in allowed_statuses:
            flash("Please select a valid courier status.", "danger")
            return redirect(url_for('courier_records'))

    conn = get_connection()

    if conn is None:
        flash("Database connection failed.", "danger")
        return redirect(url_for('courier_records'))

    cursor = None

    try:
        cursor = conn.cursor()
        cursor.execute(
            "SELECT courier_id FROM Courier WHERE courier_id = %s",
            (courier_id,)
        )

        if cursor.fetchone() is None:
            flash("Courier record not found!", "danger")
            return redirect(url_for('courier_records'))

        if request.method == 'POST':
            cursor.execute(
                """
                UPDATE Courier
                SET status = %s
                WHERE courier_id = %s
                """,
                (new_status, courier_id)
            )
            conn.commit()
            flash("Courier status updated successfully!", "success")
            return redirect(url_for('courier_records'))

        return render_template(
            'update_courier.html',
            courier_id=courier_id
        )

    except Exception as e:
        conn.rollback()
        print("Courier STATUS UPDATE Error:", e)
        flash("Unable to update courier status.", "danger")
        return redirect(url_for('courier_records'))

    finally:
        if cursor:
            cursor.close()

        conn.close()
@app.route('/delete-courier/<int:courier_id>', methods=['POST'])
def delete_courier(courier_id):

    conn = get_connection()

    if conn is None:
        flash("Database connection failed.", "danger")
        return redirect(url_for('courier_records'))

    cursor = None

    query = """
    DELETE FROM Courier
    WHERE courier_id = %s
    """

    try:
        cursor = conn.cursor()
        cursor.execute(query, (courier_id,))

        if cursor.rowcount > 0:
            conn.commit()
            flash("Courier deleted successfully!", "success")
        else:
            flash("Courier record not found!", "danger")

    except Exception as e:
        conn.rollback()
        print("Courier DELETE Error:", e)
        flash("Unable to delete courier record.", "danger")

    finally:
        if cursor:
            cursor.close()

        conn.close()

    return redirect(url_for('courier_records'))
if __name__ == "__main__":
    debug_enabled = os.getenv("FLASK_DEBUG", "").strip().lower() in {"1", "true", "yes"}
    app.run(debug=debug_enabled)
