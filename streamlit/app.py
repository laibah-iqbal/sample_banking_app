import streamlit as st
import utils

def main():
    st.set_page_config(page_title="Banking App", layout="wide")
    st.title("Banking App Dashboard")
    
    st.bar_chart(utils._get_transactions_data().set_index('date')[['number_of_transactions', 'number_of_fraudulent_transactions']],
                 x_label="Date", y_label="Count", stack="layered"
                 )
    
if __name__ == "__main__":
    main()
    